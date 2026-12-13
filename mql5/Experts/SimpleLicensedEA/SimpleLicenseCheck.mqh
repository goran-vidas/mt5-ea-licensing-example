//+------------------------------------------------------------------+
//| SimpleLicenseCheck.mqh - free example of an online licence check |
//| MIT licence, (c) 2026 MAJSTORAJ                                  |
//| Learning example only: the answer is plain text and not signed.  |
//+------------------------------------------------------------------+
// Asks the server whether `key` is valid for the current trading account.
// Returns "OK", "INVALID:<reason>" from the server, or "ERROR:<details>".
// Keys must contain only letters, digits and '-' (they are not URL-encoded here).
string SimpleLicenseCheck(const string server_url, const string key)
  {
   long account = AccountInfoInteger(ACCOUNT_LOGIN);
   if(account == 0)
      return "ERROR:not logged in to a trading account yet";

   string url = server_url + "/check?key=" + key + "&account=" + IntegerToString(account);
   char   data[];
   char   result[];
   string result_headers;

   ResetLastError();
   int status = WebRequest("GET", url, "", 5000, data, result, result_headers);
   if(status == -1)
      return "ERROR:WebRequest failed (" + IntegerToString(GetLastError()) +
             "). Add " + server_url + " in Tools > Options > Expert Advisors > Allow WebRequest";
   if(status != 200)
      return "ERROR:HTTP " + IntegerToString(status);
   return CharArrayToString(result, 0, WHOLE_ARRAY, CP_UTF8);
  }
//+------------------------------------------------------------------+
