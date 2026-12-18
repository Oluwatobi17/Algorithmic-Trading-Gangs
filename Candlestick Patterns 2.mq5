#property copyright "Learn how to develop Expert Advisors like this (With this as one of the class projects)"
#property link      "https://www.udemy.com/course/mql5-the-complete-guide-2026-incl-5-real-life-projects/?referralCode=F17445AEBB6823B4E6B6"
#property version   "1.00"
#property indicator_chart_window
#property indicator_buffers 12
#property indicator_plots 12

#property indicator_label1 "Swing Low"
#property indicator_type1 DRAW_ARROW
#property indicator_width1 2
#property indicator_color1 clrGreen

#property indicator_label2 "Swing High"
#property indicator_type2 DRAW_ARROW
#property indicator_width2 2
#property indicator_color2 clrRed

#property indicator_label3 "Bullish Harami"
#property indicator_type3 DRAW_ARROW
#property indicator_width3 2
#property indicator_color3 clrAliceBlue

#property indicator_label4 "Bearing Harami"
#property indicator_type4 DRAW_ARROW
#property indicator_width4 2
#property indicator_color4 clrYellow

#property indicator_label5 "Rising Window"
#property indicator_type5 DRAW_ARROW
#property indicator_width5 2
#property indicator_color5 clrAntiqueWhite

#property indicator_label6 "Falling Window"
#property indicator_type6 DRAW_ARROW
#property indicator_width6 2
#property indicator_color6 clrBisque

#property indicator_label7 "Bullish Marabozu"
#property indicator_type7 DRAW_ARROW
#property indicator_width7 2
#property indicator_color7 clrBlanchedAlmond

#property indicator_label8 "Bearish Marabozu"
#property indicator_type8 DRAW_ARROW
#property indicator_width8 2
#property indicator_color8 clrChocolate

#property indicator_label9 "Piercing Line"
#property indicator_type9 DRAW_ARROW
#property indicator_width9 2
#property indicator_color9 clrCoral

#property indicator_label10 "Dark Cloud"
#property indicator_type10 DRAW_ARROW
#property indicator_width10 2
#property indicator_color10 clrGainsboro

#property indicator_label11 "Bullish Three Line Strike"
#property indicator_type11 DRAW_ARROW
#property indicator_width11 2
#property indicator_color11 clrDarkTurquoise

#property indicator_label12 "Bearish Three Line Strike"
#property indicator_type12 DRAW_ARROW
#property indicator_width12 2
#property indicator_color12 clrDarkMagenta

input bool show_swing = true; // Show Swing Low/High
input bool show_harami = false; // Show Harami
input bool show_window = false; // Show Rising/Falling Window
input bool show_marabozu = false; // Show Marabozu
input bool show_pierce_line = false; // Show Piercing Line/Dark Cloud
input bool show_three_line_strike = false; // Show Three Line Strike

double SwingLow[];
double SwingHigh[];
double BullishHarami[];
double BearishHarami[];
double RisingWindow[];
double FallingWindow[];
double BullishMarabozu[];
double BearishMarabozu[];
double PiercingLine[];
double DarkCloud[];
double BullishThreeLineStrike[];
double BearishThreeLineStrike[];

int OnInit(){
   SetIndexBuffer(0, SwingLow);
   SetIndexBuffer(1, SwingHigh);
   SetIndexBuffer(2, BullishHarami);
   SetIndexBuffer(3, BearishHarami);
   SetIndexBuffer(4, RisingWindow);
   SetIndexBuffer(5, FallingWindow);
   SetIndexBuffer(6, BullishMarabozu);
   SetIndexBuffer(7, BearishMarabozu);
   SetIndexBuffer(8, PiercingLine);
   SetIndexBuffer(9, DarkCloud);
   SetIndexBuffer(10, BullishThreeLineStrike);
   SetIndexBuffer(11, BearishThreeLineStrike);
   PlotIndexSetInteger(0, PLOT_ARROW, 233);
   PlotIndexSetInteger(1, PLOT_ARROW, 234);
   PlotIndexSetInteger(2, PLOT_ARROW, 241);
   PlotIndexSetInteger(3, PLOT_ARROW, 242);
   PlotIndexSetInteger(4, PLOT_ARROW, 102);
   PlotIndexSetInteger(5, PLOT_ARROW, 103);
   PlotIndexSetInteger(6, PLOT_ARROW, 71);
   PlotIndexSetInteger(7, PLOT_ARROW, 72);
   PlotIndexSetInteger(8, PLOT_ARROW, 169);
   PlotIndexSetInteger(9, PLOT_ARROW, 174);
   PlotIndexSetInteger(10, PLOT_ARROW, 182);
   PlotIndexSetInteger(11, PLOT_ARROW, 181);
   
   ArraySetAsSeries(SwingLow, true);
   ArraySetAsSeries(SwingHigh, true);
   ArraySetAsSeries(BullishHarami, true);
   ArraySetAsSeries(BearishHarami, true);
   ArraySetAsSeries(RisingWindow, true);
   ArraySetAsSeries(FallingWindow, true);
   ArraySetAsSeries(BullishMarabozu, true);
   ArraySetAsSeries(BearishMarabozu, true);
   ArraySetAsSeries(PiercingLine, true);
   ArraySetAsSeries(DarkCloud, true);
   ArraySetAsSeries(BullishThreeLineStrike, true);
   ArraySetAsSeries(BearishThreeLineStrike, true);

   return(INIT_SUCCEEDED);
}

int OnCalculate(const int32_t rates_total,
                const int32_t prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int32_t &spread[]){
                
   if(prev_calculated==0){
      ArrayInitialize(SwingLow, 0);
      ArrayInitialize(SwingHigh, 0);
      ArrayInitialize(BullishHarami, 0);
      ArrayInitialize(BearishHarami, 0);
      ArrayInitialize(RisingWindow, 0);
      ArrayInitialize(FallingWindow, 0);
      ArrayInitialize(BullishMarabozu, 0);
      ArrayInitialize(BearishMarabozu, 0);
      ArrayInitialize(PiercingLine, 0);
      ArrayInitialize(DarkCloud, 0);
      ArrayInitialize(BullishThreeLineStrike, 0);
      ArrayInitialize(BearishThreeLineStrike, 0);
   }
   
   //if(rates_total==prev_calculated) return rates_total;
   
   int limit = iBars(Symbol(),PERIOD_CURRENT) - 5;
   
   for(int i=1; i<limit; i++){
      double low = iLow(Symbol(),PERIOD_CURRENT,i);
      double high = iHigh(Symbol(),PERIOD_CURRENT,i);
      
      if(show_swing && IsSwingLow(i)) SwingLow[i+1] = iLow(Symbol(),PERIOD_CURRENT,i+1);
      else if(show_swing && IsSwingHigh(i)) SwingHigh[i+1] = iHigh(Symbol(),PERIOD_CURRENT,i+1);
      
      if(show_harami && IsBullishHarami(i)) BullishHarami[i] = low;
      else if(show_harami && IsBearishHarami(i)) BearishHarami[i] = high;
      
      if(show_window && IsRisingWindow(i)) RisingWindow[i] = low;
      else if(show_window && IsFallingWindow(i)) FallingWindow[i] = high;
      
      if(show_marabozu && IsBullishMarabozu(i)) BullishMarabozu[i] = low;
      else if(show_marabozu && IsBearishMarabozu(i)) BearishMarabozu[i] = high;
      
      if(show_pierce_line && IsPiercingLine(i)) PiercingLine[i] = low;
      else if(show_pierce_line && IsDarkCloud(i)) DarkCloud[i] = high;
      
      if(show_three_line_strike && IsBullishThreeLineStrike(i)) BullishThreeLineStrike[i] = low;
      else if(show_three_line_strike && IsBearishThreeLineStrike(i)) BearishThreeLineStrike[i] = high;
   }
   
   return(rates_total);
}

bool IsSwingLow(int shift){
   double low = iLow(Symbol(),PERIOD_CURRENT,shift);
   double low2 = iLow(Symbol(),PERIOD_CURRENT,shift+1); /// MIDDLE
   double low3 = iLow(Symbol(),PERIOD_CURRENT,shift+2);
   
   return low2<low && low2<low3;
}

bool IsSwingHigh(int shift){
   double high = iHigh(Symbol(),PERIOD_CURRENT,shift);
   double high2 = iHigh(Symbol(),PERIOD_CURRENT,shift+1);
   double high3 = iHigh(Symbol(),PERIOD_CURRENT,shift+2);
   
   return high2>high && high2>high3;
}

bool IsBullishHarami(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift);
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   double high = iHigh(Symbol(),PERIOD_CURRENT,shift);
   double low = iLow(Symbol(),PERIOD_CURRENT,shift);
   double height = high - low;
   
   double close2 = iClose(Symbol(),PERIOD_CURRENT,shift+1);
   double open2 = iOpen(Symbol(),PERIOD_CURRENT,shift+1);
   double high2 = iHigh(Symbol(),PERIOD_CURRENT,shift+1);
   double low2 = iLow(Symbol(),PERIOD_CURRENT,shift+1);
   double height2 = high2 - low2;
   
   return close>open && close2<open2 && high2>high && height2>(1.5*height) && open2>close;
}

bool IsBearishHarami(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift);
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   double high = iHigh(Symbol(),PERIOD_CURRENT,shift);
   double low = iLow(Symbol(),PERIOD_CURRENT,shift);
   double height = high - low;
   
   double close2 = iClose(Symbol(),PERIOD_CURRENT,shift+1);
   double open2 = iOpen(Symbol(),PERIOD_CURRENT,shift+1);
   double high2 = iHigh(Symbol(),PERIOD_CURRENT,shift+1);
   double low2 = iLow(Symbol(),PERIOD_CURRENT,shift+1);
   double height2 = high2 - low2;
   
   return close<open && close2>open2 && high2>high && height2>=(1.5*height) && close>open2;
}

bool IsRisingWindow(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift);
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   double low = iLow(Symbol(),PERIOD_CURRENT,shift);
   
   double close2 = iClose(Symbol(),PERIOD_CURRENT,shift+1);
   double open2 = iOpen(Symbol(),PERIOD_CURRENT,shift+1);
   double high2 = iHigh(Symbol(),PERIOD_CURRENT,shift+1);
   
   return close>open && close2>open2 && low>high2;
}

bool IsFallingWindow(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift);
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   double high = iHigh(Symbol(),PERIOD_CURRENT,shift);
   
   double close2 = iClose(Symbol(),PERIOD_CURRENT,shift+1);
   double open2 = iOpen(Symbol(),PERIOD_CURRENT,shift+1);
   double low2 = iLow(Symbol(),PERIOD_CURRENT,shift+1);
   
   return close<open && close2<open2 && high<low2;
}

bool IsBullishMarabozu(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift);
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   double high = iHigh(Symbol(),PERIOD_CURRENT,shift);
   double low = iLow(Symbol(),PERIOD_CURRENT,shift);
   
   return close>open && close==high && low==open;
}

bool IsBearishMarabozu(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift);
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   double high = iHigh(Symbol(),PERIOD_CURRENT,shift);
   double low = iLow(Symbol(),PERIOD_CURRENT,shift);
   
   return close<open && open==high && low==close;
}

bool IsPiercingLine(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift);
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   
   double close2 = iClose(Symbol(),PERIOD_CURRENT,shift+1);
   double open2 = iOpen(Symbol(),PERIOD_CURRENT,shift+1);
   double mid2 = (close2 + open2)/2;
   
   return close>open && close2<open2 && MathAbs(open-close2)>=(_Point*10) && close>mid2;
}

bool IsDarkCloud(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift);
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   
   double close2 = iClose(Symbol(),PERIOD_CURRENT,shift+1);
   double open2 = iOpen(Symbol(),PERIOD_CURRENT,shift+1);
   double mid2 = (close2 + open2)/2;
   
   return close<open && close2>open2 && MathAbs(close-open2)>=(_Point*10) && close<mid2;
}

bool IsBullishThreeLineStrike(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift);
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   
   double close2 = iClose(Symbol(),PERIOD_CURRENT,shift+1);
   double open2 = iOpen(Symbol(),PERIOD_CURRENT,shift+1);
   
   double close3 = iClose(Symbol(),PERIOD_CURRENT,shift+2);
   double open3 = iOpen(Symbol(),PERIOD_CURRENT,shift+2);
   
   double close4 = iClose(Symbol(),PERIOD_CURRENT,shift+3);
   double open4 = iOpen(Symbol(),PERIOD_CURRENT,shift+3);
   
   return close>open && close2<open2 && close3<open3 && close4<open4 && close>open4 && close>open2 && close>open3;
}

bool IsBearishThreeLineStrike(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift);
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   
   double close2 = iClose(Symbol(),PERIOD_CURRENT,shift+1);
   double open2 = iOpen(Symbol(),PERIOD_CURRENT,shift+1);
   
   double close3 = iClose(Symbol(),PERIOD_CURRENT,shift+2);
   double open3 = iOpen(Symbol(),PERIOD_CURRENT,shift+2);
   
   double close4 = iClose(Symbol(),PERIOD_CURRENT,shift+3);
   double open4 = iOpen(Symbol(),PERIOD_CURRENT,shift+3);
   
   return close<open && close2>open2 && close3>open3 && close4>open4 && close<open4 && close<open2 && close<open3;
}