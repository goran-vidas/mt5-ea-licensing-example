//+------------------------------------------------------------------+
//| SimpleLicensedEA.mq5 - free example: an EA that trades only      |
//| while its licence key is valid. MIT licence, (c) 2026 MAJSTORAJ  |
//+------------------------------------------------------------------+
#property copyright   "2026 MAJSTORAJ"
#property version     "1.00"
#property description "Free example of an online licence check (no signatures, no grace period)."

#include "SimpleLicenseCheck.mqh"

input string LicenceServer  = "http://127.0.0.1"; // Licence server (no trailing slash)
input string LicenceKey     = "DEMO-1111-2222";   // Licence key
input int    RecheckMinutes = 60;                 // Check again every N minutes

bool     g_licensed   = false;
datetime g_next_check = 0;

void CheckLicence()
  {
   if(MQLInfoInteger(MQL_TESTER))      // WebRequest does not work in the Strategy Tester
     {
      g_licensed = true;
      return;
     }
   string answer = SimpleLicenseCheck(LicenceServer, LicenceKey);
   g_licensed = (answer == "OK");
   // A connection problem is retried after 1 minute, a server answer after RecheckMinutes.
   int wait_minutes = (StringFind(answer, "ERROR:") == 0) ? 1 : MathMax(1, RecheckMinutes);
   g_next_check = TimeLocal() + wait_minutes * 60;
   Comment("Licence: ", g_licensed ? "VALID" : answer);
   if(!g_licensed)
      Print("Licence check: ", answer);
  }

int OnInit()
  {
   EventSetTimer(60);
   CheckLicence();
   return INIT_SUCCEEDED;  // keep running so the next check can succeed (e.g. after login)
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   Comment("");
  }

void OnTimer()
  {
   if(TimeLocal() >= g_next_check)
      CheckLicence();
  }

void OnTick()
  {
   if(!g_licensed)
      return;
   // Your trading logic goes here.
  }
//+------------------------------------------------------------------+
