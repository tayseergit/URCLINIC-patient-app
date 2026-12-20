# Patient API errors

Every error is JSON with this shape (`Error` in `patient-v1.yaml`):

```json
{ "message": "slot_taken", "errors": { "field": ["…"] } }
```

- `message` holds a **code** (snake_case, never translated) for every error the app has to handle on purpose. Switch on the HTTP status first, then on `message`.
- `errors` appears only on `422` validation failures and on `409 account_exists`. Its keys are the request field names (`email`, `phone`, `civilId`, `note`, `name.first`…). For `422` the texts are readable sentences in the request's language (`X-Locale`), not codes: show them under the field.
- When `message` is empty or is not one of the codes below, use the generic text for that status.

## By status

| Status | When | `message` |
|---|---|---|
| `401` | No token, an expired token, or a revoked one | `Unauthenticated.` Clear the token and open log in. |
| `401` | Wrong email or password at `POST /login` and `POST /account/restore` | `invalid_credentials` |
| `403` | Email verification link changed or expired | `invalid_link` |
| `404` | The id does not exist or is not the patient's | `branch_not_found`, `doctor_not_found`, `appointment_not_found`, `dependant_not_found`, `report_not_found`, `notification_not_found`, or empty |
| `404` | Unknown path | empty |
| `409` | See the 409 table | a code |
| `422` | Validation failed | a sentence, plus `errors` |
| `422` | A request-level problem with no single field | a code from the 422 table |
| `429` | Too many requests (sign-in and code routes allow 8 a minute, booking 30, emergency 10) | `Too Many Attempts.` Read the `Retry-After` header (seconds). |
| `429` | A new SMS code asked for within 30 seconds of the last | `sms_cooldown` |
| `500` | Server error | `Server Error`. Show «حصل خطأ، حاول مرة ثانية». |
| `503` | No SMS or email channel for the code | `sms_unavailable` |

## 409 Conflict

| `message` | Endpoint | Meaning and what to show |
|---|---|---|
| `account_exists` | `POST /register` | The email, phone or civil ID already has an account. `errors` names the taken fields, each with `["taken"]`. No code is sent. Offer log in or «نسيت كلمة السر». (`POST /register/verify` can still answer it if someone registers the same details in the 10 minutes between.) |
| `deletion_pending` | `POST /login` | The account is deleted and can still be restored. The body also has `restoreUntil` (ISO time). Offer `POST /account/restore`. |
| `account_active` | `POST /account/restore` | The account is not deleted. Log in normally. |
| `slot_taken` | `POST /appointments` | The time is full, has passed, or is no longer published (the doctor was removed, is on leave, or the clinic changed its times). Reload the times and ask for another. |
| `idempotency_conflict` | `POST /appointments` | The same `Idempotency-Key` was sent with a different body. Make a new key for a new booking. |
| `already_started` | `POST /appointments/{id}/cancel` | The appointment time has come, so it can't be cancelled. |
| `emergency_unavailable` | `POST /branches/{id}/emergency` | The branch has turned «طوارئ ٢٤/٧» off. |
| `email_taken` | `PUT /me/email` | Another account uses this email. |
| `phone_taken` | `POST /me/phone/challenge`, `POST /me/phone/verify` | Another account uses this phone. |
| `shared_dependant` | `PUT /dependants/{id}` | The dependant is linked to more than one account, so it can't be edited from the app. |

## 422 codes (no `errors`)

| `message` | Endpoint | Meaning |
|---|---|---|
| `invalid_code` | `POST /register/verify`, `POST /me/phone/verify`, resend routes | The OTP is wrong, expired (10 minutes), or used 5 times wrongly. After 5 wrong tries, or once expired, the challenge is gone: start again or resend. |
| `invalid_credentials` | `PUT /me/password`, `PUT /me/email`, `POST /me/phone/challenge`, `DELETE /me` | The current password is wrong. |
| `invalid_token` | `POST /password/reset` | The reset link is wrong or expired. Ask for a new one. |
| `idempotency_key_required` | `POST /appointments` | The `Idempotency-Key` header is missing. |
| `invalid_key` | `POST /appointments` | The key is blank or longer than 200 characters. |
| `unknown_department` | `POST /appointments` | The doctor has several specialities and `specialityId` is missing or not one of them. |

## Not errors

- **Doctor on leave**: `GET /branches/{id}/doctors/{doctorId}/times` answers `200` with empty `times` and `leaveUntil` (the last day of the leave). Show «الطبيب في إجازة حتى [date]». Booking such a day answers `409 slot_taken`.
- **Clinic closed on that day / no times**: `200` with empty `times` and no `leaveUntil`.
- **Account suspended**: patient accounts have no suspension. A deleted account behaves as `deletion_pending` above.
