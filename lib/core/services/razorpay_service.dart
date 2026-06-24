import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../constants/app_config.dart';

typedef PaymentSuccessCallback = void Function(PaymentSuccessResponse);
typedef PaymentFailureCallback = void Function(PaymentFailureResponse);
typedef ExternalWalletCallback = void Function(ExternalWalletResponse);

class RazorpayService {
  late Razorpay _razorpay;

  void initialize({
    required PaymentSuccessCallback onSuccess,
    required PaymentFailureCallback onFailure,
    required ExternalWalletCallback onExternalWallet,
  }) {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, onSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, onFailure);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, onExternalWallet);
  }

  void openCheckout({
    required String orderId,
    required int amountInPaise,
    required String userEmail,
    required String userName,
    required String userPhone,
    String? description,
  }) {
    final options = {
      'key': AppConfig.razorpayKeyId,
      'order_id': orderId,
      'amount': amountInPaise,
      'name': AppConfig.appName,
      'description': description ?? 'Order Payment',
      'prefill': {
        'contact': userPhone,
        'email': userEmail,
        'name': userName,
      },
      'theme': {'color': '#6B8F4C'},
    };
    _razorpay.open(options);
  }

  void dispose() => _razorpay.clear();
}
