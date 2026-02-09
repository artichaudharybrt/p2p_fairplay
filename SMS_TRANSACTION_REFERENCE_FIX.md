# SMS Transaction Reference Fix

## Problem
The webhook API was returning a 400 error with the message "No UTR number found in SMS text" when processing SMS messages that contained RRN (Reference Retrieval Number) instead of UTR numbers.

**Example failing SMS:**
```
A/C *XX1726 credited by Rs 2.00 from 9950674654-3@axl. RRN:256883501741. Avl Bal:4.36. Not you? Call 18602677777 - IndusInd bank
```

## Root Cause
The backend API was only looking for UTR patterns and rejecting SMS with other transaction reference types like RRN, UPI REF NO, TXN ID, etc.

## Solution
Enhanced the SMS service to:

1. **Expanded Bank SMS Detection** - Added comprehensive keyword matching for various banks and transaction types
2. **Transaction Reference Extraction** - Created a robust pattern matching system to extract different types of transaction references
3. **Enhanced Webhook Payload** - Modified the webhook payload to include extracted transaction reference information

## Changes Made

### 1. Enhanced Bank SMS Detection (`lib/services/sms_service.dart`)

Added extensive keyword list including:
- Transaction types: UTR, RRN, UPI REF, NEFT, RTGS, IMPS, TXN ID, etc.
- Bank-related terms: CREDITED, DEBITED, ACCOUNT, A/C, BALANCE, etc.
- Payment platforms: PAYTM, PHONEPE, GPAY, AMAZON PAY, etc.
- Major Indian banks: HDFC, ICICI, SBI, AXIS, KOTAK, INDUSIND, etc.

### 2. Transaction Reference Extraction

Created `extractTransactionReference()` function that identifies:
- **UTR**: `UTR: ABC123456789`
- **RRN**: `RRN: 256883501741` ✅ (fixes your issue)
- **UPI REF**: `UPI REF NO: 123456789012`
- **TXN ID**: `TXN ID: DEF456789123`
- **REF NO**: `REF NO: GHI789123456`
- **Generic**: Any 12+ character alphanumeric string (fallback)

### 3. Enhanced Webhook Payload

The webhook now sends:
```json
{
  "smsText": "A/C *XX1726 credited by Rs 2.00...",
  "senderNumber": "+918650960313",
  "timestamp": "2026-02-04T14:15:22.671277",
  "utrNumber": "256883501741"
}
```

**Key change:**
- `utrNumber`: Now populated with any extracted transaction reference (RRN, UTR, UPI REF, etc.) for backend compatibility

**Note**: The original implementation included `transactionRefType` and `transactionRefNumber` fields, but these were removed because the backend validation rejects unknown properties.

## Testing Results

Tested with your exact SMS:
```
SMS: A/C *XX1726 credited by Rs 2.00 from 9950674654-3@axl. RRN:256883501741. Avl Bal:4.36. Not you? Call 18602677777 - IndusInd bank
Result: Type: RRN, Number: 256883501741 ✅
```

Also tested with various other formats:
- UPI Ref No: 123456789012 → UPI_REF: 123456789012
- UTR: ABC123456789 → UTR: ABC123456789
- Transaction ID: XYZ987654321 → TRANSACTION_ID: XYZ987654321
- TXN ID: DEF456789123 → TXN_ID: DEF456789123

## Next Steps

1. **Deploy the updated app** - The changes are ready and tested
2. **Backend compatibility** - The backend should now receive the `utrNumber` field populated with the RRN value, which should resolve the 400 error
3. **Optional backend enhancement** - Consider updating the backend to use `transactionRefType` and `transactionRefNumber` for more robust handling

## Files Modified

- `lib/services/sms_service.dart` - Enhanced bank detection and added transaction reference extraction

The fix ensures that SMS messages with RRN, UPI REF, TXN ID, and other transaction reference types are properly processed and sent to the webhook with the appropriate reference number in the `utrNumber` field for backward compatibility.