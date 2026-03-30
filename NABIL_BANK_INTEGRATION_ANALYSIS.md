# Nabil Bank Integration - Code Analysis & Architecture

## Current Payment Gateway Architecture Overview

### 1. **Controller Structure**
Location: `/app/Http/Controllers/Payment/`

All payment gateways follow a consistent pattern:
- **BkashController** (258 lines)
- **NagadController** (188 lines)
- **StripeController**
- **PaypalController**
- And 17+ others

### 2. **Key Methods in Controllers**

Every payment controller implements:

```php
public function pay()
{
    // Determine payment type from session
    // Calculate amount based on:
    // - cart_payment
    // - order_re_payment
    // - wallet_payment
    // - customer_package_payment
    // - seller_package_payment
}

public function create_payment()
{
    // Initialize API request
    // Call payment gateway API
    // Redirect to gateway
}

public function callback(Request $request)
{
    // Handle gateway response
    // Verify transaction
    // Route to success/failure views
}

public function success(Request $request)
{
    // Process payment confirmation
    // Route to appropriate controller based on payment_type:
    // - CheckoutController->checkout_done()
    // - WalletController->wallet_payment_done()
    // - CustomerPackageController->purchase_payment_done()
    // - SellerPackageController->purchase_payment_done()
}
```

### 3. **Session Variables Used**

Payment controllers rely on these session keys:
```php
Session::get('payment_type')        // Type: cart_payment, wallet_payment, etc.
Session::get('payment_data')        // Additional data (order_id, amount, etc.)
Session::get('combined_order_id')   // For cart payments
Session::get('payment_details')     // Gateway response details
```

### 4. **Routes Structure**

Location: `/routes/web.php`

Example (BKash):
```php
Route::controller(BkashController::class)->group(function () {
    Route::get('/bkash/pay', 'pay')->name('bkash.pay');
    Route::get('/bkash/create-payment', 'create_payment')->name('bkash.create_payment');
    Route::any('/bkash/payment-callback', 'callback')->name('bkash.callback');
    Route::get('/bkash/success', 'success')->name('bkash.success');
    Route::get('/bkash/fail', 'fail')->name('bkash.fail');
});
```

### 5. **Database Structure**

**payment_methods** table:
```sql
id       INT (Primary Key)
name     VARCHAR (e.g., 'paypal', 'stripe', 'bkash', etc.)
active   TINYINT (0/1 - enabled/disabled)
addon_identifier  VARCHAR (NULL for core, addon name for addons)
created_at, updated_at  TIMESTAMPS
```

Current entry count: 20+ methods including:
- paypal, stripe, sslcommerz, instamojo, razorpay
- bkash, nagad, aamarpay, paystack, payhere
- And more...

### 6. **Configuration Files**

Located: `/config/`

Examples:
- `config/nagad.php` - Nagad config
- `config/paystack.php` - Paystack config
- Can also use `.env` variables directly

### 7. **Views/Frontend Integration**

**Payment method selector:**
```php
// /resources/views/partials/online_payment_options.blade.php
@foreach (get_activate_payment_methods() as $payment_method)
    <option value="{{ $payment_method->name }}">
        {{ ucfirst(translate($payment_method->name)) }}
    </option>
@endforeach
```

**Payment configuration UI:**
```
/resources/views/backend/setup_configurations/payment_method/
├── index.blade.php
└── partials/
    ├── paypal.blade.php
    ├── stripe.blade.php
    ├── bkash.blade.php
    ├── nagad.blade.php
    └── ... (one for each gateway)
```

**Payment icon:**
```
/public/assets/img/cards/
├── paypal.png
├── stripe.png
├── bkash.png
├── nagad.png
└── ... (matching payment_methods.name)
```

### 8. **Helper Functions Used**

From framework helpers:
```php
get_activate_payment_methods()  // Get enabled payment methods
get_setting('setting_name')     // Get system setting
translate($text)                // Multi-language support
env('ENV_VAR')                  // Environment variables
```

### 9. **Environment Variables Pattern**

Each gateway needs:
```env
# For Nagad
NAGAD_MERCHANT_ID=xxx
NAGAD_MERCHANT_NUMBER=xxx
NAGAD_SANDBOX_MODE=sandbox
NAGAD_CALLBACK_URL=callback_url

# For BKash
BKASH_SANDBOX=1
BKASH_CHECKOUT_APP_KEY=xxx
BKASH_CHECKOUT_APP_SECRET=xxx
BKASH_CHECKOUT_USER_NAME=xxx
BKASH_CHECKOUT_PASSWORD=xxx

# Pattern: [GATEWAY_UPPERCASE]_CONFIG_NAME
```

### 10. **Payment Flow Sequence**

```
1. User selects payment method at checkout
2. POST to gateway's pay() method
3. Session stores: payment_type, payment_data, combined_order_id
4. Redirect to create_payment()
5. Build API request
6. Redirect user to gateway
7. User completes payment on gateway
8. Gateway redirects to callback()
9. Callback validates and processes
10. Redirect to success() if valid
11. success() routes to appropriate completion handler
12. User sees confirmation
```

### 11. **BKash Specific Implementation**

Key differences to note:
```php
// Uses token-based authentication
private function getToken()  // Gets auth token first
private function execute()   // Execute payment
private function query()     // Query payment status

// Base URL varies based on sandbox mode
if (get_setting('bkash_sandbox', 1)) {
    $this->base_url = "https://tokenized.sandbox.bka.sh/...";
} else {
    $this->base_url = "https://tokenized.pay.bka.sh/...";
}
```

### 12. **Nagad Specific Implementation**

Key differences:
```php
// Uses utility class for encryption
use App\Utility\NagadUtility;

// Methods include:
public function tnx($id, $status = false)          // Transaction ID
public function amount($amount)                     // Amount setter
// Fluent interface pattern: $nagad->tnx($id)->amount($amt)

// Encryption-based security
NagadUtility::EncryptDataWithPublicKey(json_encode($data))
NagadUtility::SignatureGenerate(json_encode($data))
```

### 13. **Common Error Patterns**

Controllers handle:
- Invalid status responses
- Missing payment ID
- Transaction status variations (Initiated, Completed, Failed)
- Cancel requests
- Timeout handling

---

## Implementation Requirements for Nabil Bank

### 1. **Files to Create**

```
app/Http/Controllers/Payment/NabilBankController.php
config/nabil-bank.php
resources/views/backend/setup_configurations/payment_method/partials/nabil_bank.blade.php
public/assets/img/cards/nabil_bank.png
app/Utility/NabilBankUtility.php (if needed)
```

### 2. **Database Entry to Add**

```sql
INSERT INTO payment_methods (name, active, addon_identifier, created_at, updated_at)
VALUES ('nabil_bank', 0, NULL, NOW(), NOW());
```

### 3. **Routes to Add**

```php
Route::controller(NabilBankController::class)->group(function () {
    Route::get('/nabil-bank/pay', 'pay')->name('nabil-bank.pay');
    Route::post('/nabil-bank/create-payment', 'create_payment')->name('nabil-bank.create_payment');
    Route::any('/nabil-bank/payment-callback', 'callback')->name('nabil-bank.callback');
    Route::any('/nabil-bank/payment-ipn', 'ipn')->name('nabil-bank.ipn');
    Route::get('/nabil-bank/success', 'success')->name('nabil-bank.success');
    Route::get('/nabil-bank/fail', 'fail')->name('nabil-bank.fail');
});
```

### 4. **Environment Variables to Add**

```env
NABIL_BANK_SANDBOX=1
NABIL_BANK_MERCHANT_CODE=your_merchant_code
NABIL_BANK_API_KEY=your_api_key
NABIL_BANK_API_SECRET=your_api_secret
NABIL_BANK_CALLBACK_URL=http://127.0.0.1:8000/nabil-bank/payment-callback
NABIL_BANK_IPN_URL=http://127.0.0.1:8000/nabil-bank/payment-ipn
```

### 5. **Key Implementation Points**

✅ Must follow exact payment type detection (cart_payment, wallet_payment, etc.)
✅ Must implement all 5 payment types
✅ Must use proper session handling
✅ Must redirect to correct success handler
✅ Must validate gateway responses
✅ Must handle both callback and IPN
✅ Must support admin configuration UI
✅ Must have payment method icon (PNG)
✅ Must register in routes/web.php
✅ Must add entry to payment_methods table

---

## Key Architecture Decisions

1. **Stateless API calls** - All using cURL for HTTP requests
2. **Session-based payment flow** - No database transaction record until callback success
3. **Payment type routing** - Single success() method handles all payment types via payment_type session
4. **Async callback handling** - Both synchronous callback and async IPN support
5. **Admin toggle** - Enabled/disabled via payment_methods.active field
6. **Multi-language support** - All strings use translate() function
7. **Configuration flexibility** - Both env variables and config files supported

---

## Testing Checklist

- [ ] Sandbox environment working
- [ ] Token generation/authentication
- [ ] Payment creation API call
- [ ] Callback validation
- [ ] IPN handling
- [ ] All payment types (cart, wallet, customer_package, seller_package, order_re_payment)
- [ ] Success redirection
- [ ] Failure handling
- [ ] Admin enable/disable toggle
- [ ] Configuration UI display
- [ ] Multi-language message display
- [ ] Session variable management
- [ ] Error logging
