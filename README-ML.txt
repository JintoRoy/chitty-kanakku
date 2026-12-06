CHITTY KANAKKU V2 — പുതിയ Admin / Member പതിപ്പ്

പ്രധാന സൗകര്യങ്ങൾ
- Admin, Member വേർതിരിച്ച Email + Password Login.
- എല്ലാ ആഴ്ചയും ഞായറാഴ്ച Meeting തുറന്ന് ഓരോ അംഗത്തിന്റെയും ആ ആഴ്ചയിലെ നിക്ഷേപം രേഖപ്പെടുത്താം.
- ഓരോ അംഗത്തിനും ഒരു ഞായറാഴ്ച യോഗത്തിൽ ഒരു നിക്ഷേപ എൻട്രി മാത്രം; വീണ്ടും തുക നൽകിയാൽ അതേ എൻട്രി പുതുക്കും.
- യോഗത്തിൽ നിക്ഷേപിച്ചവർ / നിക്ഷേപിക്കാത്തവർ, ആകെ തുക എന്നിവ കാണാം.
- അംഗങ്ങൾക്ക് സ്വന്തം ആകെ നിക്ഷേപം, ഐച്ഛിക നിക്ഷേപ ലക്ഷ്യത്തിലേക്കുള്ള ബാക്കി, ലോൺ മുതലയുടെ ബാക്കി, പലിശ കുടിശ്ശിക, ഇടപാട് ചരിത്രം കാണാം.
- Admin-ന് അംഗങ്ങളെ സൃഷ്ടിക്കാം; നിക്ഷേപം തിരുത്താനും മായ്ക്കാനും കഴിയും.
- Loan issue, principal repayment, interest repayment, date-wise deposit report, CSV export.
- മലയാളം / English, Dark / Light mode, PWA install.

സുപ്രധാന കുറിപ്പ്
- പഴയ `chitty_vault` പട്ടിക ഈ പതിപ്പ് ഉപയോഗിക്കുന്നില്ല. അത് മായ്ക്കേണ്ടതില്ല.
- V2 SQL-ൽ `profiles`, `members`, `meetings`, `deposits`, `loans`, `loan_payments`, `fund_entries` എന്നിവ സൃഷ്ടിക്കുന്നു. SQL വീണ്ടും പ്രവർത്തിപ്പിക്കുമ്പോൾ നിലവിലുള്ള രേഖകൾ DROP ചെയ്യില്ല; CREATE IF NOT EXISTS / ADD COLUMN IF NOT EXISTS ഉപയോഗിക്കുന്നു.
- `savings_target` ഐച്ഛികമാണ്. ഒരു അംഗത്തിന് ലക്ഷ്യത്തുക നിശ്ചയിച്ചാൽ മാത്രമേ Member Login-ൽ “ലക്ഷ്യത്തിലേക്ക് ബാക്കി” കാണിക്കൂ. ലക്ഷ്യമില്ലെങ്കിൽ ബാക്കി തുക കണക്കാക്കില്ല.
- ഈ ചിട്ടി ലേലം അടിസ്ഥാനമാക്കിയതല്ല. നിക്ഷേപം ഞായറാഴ്ചത്തെ യോഗത്തിൽ അംഗം നൽകുന്ന വ്യത്യസ്ത തുകയാണ്.
- പലിശ നിരക്ക് ഡിഫോൾട്ട് 0.5% പ്രതിമാസം (₹100-ന് ₹0.50). കണക്കാക്കൽ loan anniversary അടിസ്ഥാനമാക്കിയുള്ള പൂർണ്ണ മാസങ്ങൾ; principal repayment അടുത്ത മാസപ്പിരിവ് മുതൽ പലിശ കുറയ്ക്കുന്ന ലളിതമായ രീതി. ഭാഗിക മാസത്തിന് പലിശ കണക്കാക്കുന്നില്ല. നിങ്ങളുടെ കുടുംബശ്രീയുടെ കൃത്യമായ രീതി ഇതിൽ നിന്ന് വ്യത്യസ്തമാണെങ്കിൽ യഥാർത്ഥ കണക്കുകൾ ചേർക്കുന്നതിന് മുമ്പ് തിരുത്തണം.
- Cash balance Dashboard-ൽ ഏകദേശ കണക്കാണ്; മറ്റ് ചെലവുകളും വരവുകളും ഇപ്പോൾ UI-യിൽ രേഖപ്പെടുത്തുന്നില്ല. അതിനാൽ ഔദ്യോഗിക കാഷ് ബുക്കായി ഉപയോഗിക്കുന്നതിന് മുമ്പ് cash adjustment UI കൂടി വേണം.
- നിലവിലെ UI-യിൽ loan / repayment edit-delete, member profile edit, PDF report, audit log എന്നിവ ഇനിയും പൂർത്തിയായിട്ടില്ല. യഥാർത്ഥ പണം കൈകാര്യം ചെയ്യുന്നതിന് മുമ്പ് test account-കൾ ഉപയോഗിച്ച് പരിശോധന നടത്തുക.

SETUP
1. Supabase > SQL Editor-ൽ ഈ ZIP-യിലെ `supabase-schema.sql` തുറന്ന് മുഴുവൻ Run ചെയ്യുക.
2. `supabase-config.js`-ൽ Project URL, Publishable key ചേർക്കുക. `sb_publishable_...` മാത്രം; `sb_secret_...` അല്ലെങ്കിൽ service_role key ഒരിക്കലും frontend-ൽ ഇടരുത്.
3. Supabase > Authentication > Users > Add user വഴി Admin email/password സൃഷ്ടിക്കുക.
4. SQL Editor-ൽ YOUR-ADMIN-EMAIL-ന് പകരം Admin email നൽകി Run ചെയ്യുക:
   update public.profiles p set role='admin'
   from auth.users u where p.user_id=u.id and lower(u.email)=lower('YOUR-ADMIN-EMAIL');
5. Member creation Edge Function deploy ചെയ്യണം. Supabase CLI install ചെയ്ത് project link ചെയ്തശേഷം project folder-ൽ:
   supabase functions deploy admin-create-member
   Supabase deploy/runtime environment-ൽ SUPABASE_URL, SUPABASE_ANON_KEY, SUPABASE_SERVICE_ROLE_KEY ഉണ്ടായിരിക്കണം. Service role key browser code-ൽ ഇടരുത്.
6. GitHub repository root-ൽ ZIP-യിലെ files upload/replace කර Commit ചെയ്യുക. GitHub Pages deploy complete ആയശേഷം site തുറക്കുക.
7. ആദ്യം Admin account-ൽ login ചെയ്ത് ഒരു test member സൃഷ്ടിക്കുക. വേറൊരു browser/private window-ൽ member login പരിശോധിക്കുക. Member മറ്റൊരാളുടെ ഡാറ്റ കാണാനാകില്ലെന്ന് RLS പരിശോധിക്കുക.

പഴയ GitHub `supabase-config.js`-ൽ ഇതിനകം Project URL / Publishable key ചേർത്തിട്ടുണ്ടെങ്കിൽ പുതിയ ZIP upload ചെയ്യുമ്പോൾ ആ രണ്ടു മൂല്യങ്ങളും വീണ്ടും ചേർക്കുക.
