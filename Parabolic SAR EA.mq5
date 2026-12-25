#property copyright "Learn how to develop Expert Advisors like this (With this as one of the class projects)"
#property link      "https://www.udemy.com/course/mql5-the-complete-guide-2026-incl-5-real-life-projects/?referralCode=F17445AEBB6823B4E6B6"
#property version   "1.00"

#include <Trade\trade.mqh>
CTrade trade;

#include <Trade\PositionInfo.mqh>
CPositionInfo pinfo;

input group "GENERAL SETTINGS"
input int magic = 26032026; // Magic Number
input double lot = 0.01; // Lotsize
input double reward = 1.5; // Reward to Risk
input ENUM_TIMEFRAMES timeframe = PERIOD_M15; // Timeframe
input bool use_trailing = false; // Use Trailing
input string comment = "Parabolic SAR EA"; // Trade Comment

input group "PARABOLIC SAR SETTINGS"
input double step = 0.02; // Step
input double maximum = 0.2; // Maximum

int handle_sar;
int handle_ma;
datetime last_bar;

int OnInit(){
   trade.SetExpertMagicNumber(magic);
   
   handle_sar = iSAR(Symbol(),timeframe,step,maximum);
   handle_ma = iMA(Symbol(),timeframe,200,0,MODE_EMA,PRICE_CLOSE);
   
   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason){

}

void OnTick(){
   SAR();
}

void SAR(){
   int trade_index = lastPositionIndex();
   double Ask = SymbolInfoDouble(Symbol(),SYMBOL_ASK);
   double Bid = SymbolInfoDouble(Symbol(),SYMBOL_BID);
   
   if(trade_index==-1){
      double sar[];
      CopyBuffer(handle_sar,0,0,5,sar);
      ArraySetAsSeries(sar, true);
      
      double ma[];
      CopyBuffer(handle_ma,0,0,5,ma);
      ArraySetAsSeries(ma,true);
      
      double high = iHigh(Symbol(),timeframe,1);
      double high2 = iHigh(Symbol(),timeframe,2);
      double low = iLow(Symbol(),timeframe,1);
      double low2 = iLow(Symbol(),timeframe,2);
      
      if(low>ma[1] && sar[1]<low && sar[2]>high2){
         double stop = sar[1];
         double sl = Ask - stop;
         double target = Ask + (reward*sl);
         
         bool res = trade.Buy(lot,Symbol(),Ask,stop,target,comment);
         if(res==false) Print("OrderSend Error #", GetLastError());
      }else if(high<ma[1] && sar[1]>high && sar[2]<low2){
         double stop = sar[1];
         double sl = stop - Bid;
         double target = Bid - (reward*sl);
         
         bool res = trade.Sell(lot,Symbol(),Bid,stop,target,comment);
         if(res==false) Print("OrderSend Error #", GetLastError());
      }
   }else{
      if(use_trailing && last_bar!=iTime(Symbol(),timeframe,0) && pinfo.SelectByIndex(trade_index)){
         double sar[];
         CopyBuffer(handle_sar,0,0,2,sar);
         ArraySetAsSeries(sar, true);
         
         if(pinfo.StopLoss()!=sar[1]) bool response = trade.PositionModify(pinfo.Ticket(),sar[1],pinfo.TakeProfit());
         
         last_bar = iTime(Symbol(),timeframe,0);
      }
   }
}

int lastPositionIndex(){
   for(int i=PositionsTotal()-1; i>=0; i--){
      if(pinfo.SelectByIndex(i) && pinfo.Symbol()==Symbol() && pinfo.Magic()==magic) return i;
   }
   
   return -1;
}