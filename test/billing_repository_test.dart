import 'package:dio/dio.dart';
import 'package:flip_focus/data/network/api_client.dart';
import 'package:flip_focus/data/network/token_store.dart';
import 'package:flip_focus/data/repositories/billing_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'support/fake_dio_adapter.dart';
import 'support/in_memory_secure_store.dart';

ApiClient _buildClient(FakeHandler handler) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test'))
    ..httpClientAdapter = FakeDioAdapter(handler);
  return ApiClient(
    dio: dio,
    tokenStore: TokenStore(storage: InMemorySecureStore()),
  );
}

PurchaseDetails _purchase({
  required PurchaseStatus status,
  String productID = vipProductId,
  String token = 'purchase-token-1',
}) => PurchaseDetails(
  productID: productID,
  status: status,
  transactionDate: '1750000000000',
  verificationData: PurchaseVerificationData(
    localVerificationData: 'local',
    serverVerificationData: token,
    source: 'google_play',
  ),
)..pendingCompletePurchase = false;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BillingRepository.refreshEntitlement', () {
    test('sets hasVip from the server response', () async {
      final repo = BillingRepository(
        apiClient: _buildClient(
          (options) => const FakeResponse(200, {
            'hasEntitlement': true,
            'productId': vipProductId,
          }),
        ),
        purchaseStream: const Stream.empty(),
      );

      await repo.refreshEntitlement();

      expect(repo.hasVip, isTrue);
    });

    test('keeps the last known value on network failure', () async {
      final repo = BillingRepository(
        apiClient: _buildClient(
          (options) => const FakeResponse(500, {'error': 'boom'}),
        ),
        purchaseStream: const Stream.empty(),
      );

      await repo.refreshEntitlement();

      expect(repo.hasVip, isFalse);
    });
  });

  group('BillingRepository.handlePurchaseUpdates', () {
    test('verifies a purchased transaction with the server and sets hasVip', () async {
      RequestOptions? seen;
      final repo = BillingRepository(
        apiClient: _buildClient((options) {
          seen = options;
          return const FakeResponse(200, {
            'productId': vipProductId,
            'status': 'active',
          });
        }),
        purchaseStream: const Stream.empty(),
      );

      await repo.handlePurchaseUpdates([
        _purchase(status: PurchaseStatus.purchased),
      ]);

      expect(seen?.path, '/v1/billing/google/verify');
      expect((seen?.data as Map)['purchaseToken'], 'purchase-token-1');
      expect(repo.hasVip, isTrue);
      expect(repo.isPurchasing, isFalse);
    });

    test('records the error and stops purchasing on a failed transaction', () async {
      final repo = BillingRepository(
        apiClient: _buildClient((options) => const FakeResponse(200, {})),
        purchaseStream: const Stream.empty(),
      );
      repo.isPurchasing = true;

      await repo.handlePurchaseUpdates([
        _purchase(status: PurchaseStatus.error),
      ]);

      expect(repo.isPurchasing, isFalse);
      expect(repo.lastError, isNotNull);
      expect(repo.hasVip, isFalse);
    });

    test('leaves hasVip false when the server rejects the purchase', () async {
      final repo = BillingRepository(
        apiClient: _buildClient(
          (options) => const FakeResponse(402, {'error': 'not valid'}),
        ),
        purchaseStream: const Stream.empty(),
      );

      await repo.handlePurchaseUpdates([
        _purchase(status: PurchaseStatus.purchased),
      ]);

      expect(repo.hasVip, isFalse);
      expect(repo.lastError, isNotNull);
    });

    test('ignores pending transactions', () async {
      var calls = 0;
      final repo = BillingRepository(
        apiClient: _buildClient((options) {
          calls++;
          return const FakeResponse(200, {});
        }),
        purchaseStream: const Stream.empty(),
      );

      await repo.handlePurchaseUpdates([
        _purchase(status: PurchaseStatus.pending),
      ]);

      expect(calls, 0);
      expect(repo.hasVip, isFalse);
    });
  });
}
