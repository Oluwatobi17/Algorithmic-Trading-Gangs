#property copyright "Learn how to develop Expert Advisors like this (With this as one of the class projects)"
#property link      "https://www.udemy.com/course/mql5-the-complete-guide-2026-incl-5-real-life-projects/?referralCode=F17445AEBB6823B4E6B6"
#property version   "1.00"
#property icon "\\Images\\mql5_academy_logo.ico"
#property indicator_chart_window
#property indicator_buffers 9
#property indicator_plots 9

#property indicator_label1 "Bullish Engulfing"
#property indicator_color1 clrGreen
#property indicator_width1 2
#property indicator_type1 DRAW_ARROW

#property indicator_label2 "Bearish Engulfing"
#property indicator_color2 clrRed
#property indicator_width2 2
#property indicator_type2 DRAW_ARROW

#property indicator_label3 "3 White Soldiers"
#property indicator_color3 clrMediumBlue
#property indicator_width3 2
#property indicator_type3 DRAW_ARROW

#property indicator_label4 "3 Black Crows"
#property indicator_color4 clrPurple
#property indicator_width4 2
#property indicator_type4 DRAW_ARROW

#property indicator_label5 "Bullish PinBar"
#property indicator_color5 clrYellow
#property indicator_width5 2
#property indicator_type5 DRAW_ARROW

#property indicator_label6 "Bearish PinBar"
#property indicator_color6 clrGray
#property indicator_width6 2
#property indicator_type6 DRAW_ARROW

#property indicator_label7 "Morning Star"
#property indicator_color7 clrAliceBlue
#property indicator_width7 2
#property indicator_type7 DRAW_ARROW

#property indicator_label8 "Evening Star"
#property indicator_color8 clrBisque
#property indicator_width8 2
#property indicator_type8 DRAW_ARROW

#property indicator_label9 "Doji"
#property indicator_color9 clrBisque
#property indicator_width9 2
#property indicator_type9 DRAW_ARROW

input bool show_engulfing = true; // Show Engulfing
input bool show_soldiers = false; // Show White Soldiers/Black Crows
input bool show_pinbar = false; // Show PinBar
input bool show_star = false; // Show Morning/Evening Star
input bool show_doji = false; // Show Doji

double BullishEngulfing[];
double BearishEngulfing[];
double WhiteSoldiers[];
double BlackCrows[];
double BullishPinBar[];
double BearishPinBar[];
double MorningStar[];
double EveningStar[];
double Doji[];

int OnInit(){
   SetIndexBuffer(0, BullishEngulfing);
   SetIndexBuffer(1, BearishEngulfing);
   SetIndexBuffer(2, WhiteSoldiers);
   SetIndexBuffer(3, BlackCrows);
   SetIndexBuffer(4, BullishPinBar);
   SetIndexBuffer(5, BearishPinBar);
   SetIndexBuffer(6, MorningStar);
   SetIndexBuffer(7, EveningStar);
   SetIndexBuffer(8, Doji);
   
   PlotIndexSetInteger(0, PLOT_ARROW, 221);
   PlotIndexSetInteger(1, PLOT_ARROW, 222);
   PlotIndexSetInteger(2, PLOT_ARROW, 142);
   PlotIndexSetInteger(3, PLOT_ARROW, 142);
   PlotIndexSetInteger(4, PLOT_ARROW, 233);
   PlotIndexSetInteger(5, PLOT_ARROW, 234);
   PlotIndexSetInteger(6, PLOT_ARROW, 74);
   PlotIndexSetInteger(7, PLOT_ARROW, 76);
   PlotIndexSetInteger(8, PLOT_ARROW, 85);
   
   ArraySetAsSeries(BullishEngulfing, true);
   ArraySetAsSeries(BearishEngulfing, true);
   ArraySetAsSeries(WhiteSoldiers, true);
   ArraySetAsSeries(BlackCrows, true);
   ArraySetAsSeries(BullishPinBar, true);
   ArraySetAsSeries(BearishPinBar, true);
   ArraySetAsSeries(MorningStar, true);
   ArraySetAsSeries(EveningStar, true);
   ArraySetAsSeries(Doji, true);
   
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
                
   if(rates_total==prev_calculated) return rates_total;
   
   if(prev_calculated==0){
      ArrayInitialize(BullishEngulfing, 0);
      ArrayInitialize(BearishEngulfing, 0);
      ArrayInitialize(WhiteSoldiers, 0);
      ArrayInitialize(BlackCrows, 0);
      ArrayInitialize(BullishPinBar, 0);
      ArrayInitialize(BearishPinBar, 0);
      ArrayInitialize(MorningStar, 0);
      ArrayInitialize(EveningStar, 0);
      ArrayInitialize(Doji, 0);
   }
   
   int limit = iBars(Symbol(),PERIOD_CURRENT) - 5;
   
   for(int i=1; i<limit; i++){
      double low = iLow(Symbol(),PERIOD_CURRENT,i);
      double high = iHigh(Symbol(),PERIOD_CURRENT,i);
      
      if(show_engulfing && IsBullishEngulfing(i)) BullishEngulfing[i] = low;
      else if(show_engulfing && IsBearishEngulfing(i)) BearishEngulfing[i] = high;
      
      else if(show_soldiers && IsWhiteSoldiers(i)) WhiteSoldiers[i] = low;
      else if(show_soldiers && IsBlackCrows(i))BlackCrows[i] = high;
      
      else if(show_pinbar && IsBullishPinBar(i)) BullishPinBar[i] = low;
      else if(show_pinbar && IsBearishPinBar(i)) BearishPinBar[i] = high;
      
      else if(show_star && IsMorningStar(i)) MorningStar[i] = low;
      else if(show_star && IsEveningStar(i)) EveningStar[i] = high;
      
      else if(show_doji && IsDoji(i)) Doji[i] = low;
   }
   
   return(rates_total);
}

bool IsBullishEngulfing(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift); // RIGHT HAND
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   double height = iHigh(Symbol(),PERIOD_CURRENT,shift) - iLow(Symbol(),PERIOD_CURRENT,shift);
   double close2 = iClose(Symbol(),PERIOD_CURRENT,shift+1); // LEFT HAND
   double open2 = iOpen(Symbol(),PERIOD_CURRENT,shift+1);
   double height2 = iHigh(Symbol(),PERIOD_CURRENT,shift+1) - iLow(Symbol(),PERIOD_CURRENT,shift+1);
   
   return close>open && close2<open2 && close>open2 && open<=close2 && height>height2;
}

bool IsBearishEngulfing(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift); // RIGHT HAND
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   double height = iHigh(Symbol(),PERIOD_CURRENT,shift) - iLow(Symbol(),PERIOD_CURRENT,shift);
   double close2 = iClose(Symbol(),PERIOD_CURRENT,shift+1); // LEFT HAND
   double open2 = iOpen(Symbol(),PERIOD_CURRENT,shift+1);
   double height2 = iHigh(Symbol(),PERIOD_CURRENT,shift+1) - iLow(Symbol(),PERIOD_CURRENT,shift+1);
   
   return close<open && close2>open2 && open>=close2 && close<open2 && height>height2;
}

bool IsWhiteSoldiers(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift);
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   double close2 = iClose(Symbol(),PERIOD_CURRENT,shift+1); 
   double open2 = iOpen(Symbol(),PERIOD_CURRENT,shift+1);
   double close3 = iClose(Symbol(),PERIOD_CURRENT,shift+2);
   double open3 = iOpen(Symbol(),PERIOD_CURRENT,shift+2);
   
   return close>open && close2>open2 && close3>open3;
}

bool IsBlackCrows(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift);
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   double close2 = iClose(Symbol(),PERIOD_CURRENT,shift+1); 
   double open2 = iOpen(Symbol(),PERIOD_CURRENT,shift+1);
   double close3 = iClose(Symbol(),PERIOD_CURRENT,shift+2);
   double open3 = iOpen(Symbol(),PERIOD_CURRENT,shift+2);
   
   return close<open && close2<open2 && close3<open3;
}

int IsBullishPinBar(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift);
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   double low = iLow(Symbol(),PERIOD_CURRENT,shift);
   double high = iHigh(Symbol(),PERIOD_CURRENT,shift);
   
   double body = MathAbs( close - open );
   double tail = MathMin(open, close) - low;
   double top_wick = high - MathMax(open, close);
   
   return tail>=(2.5*body) && body>=(2*top_wick);
}

int IsBearishPinBar(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift);
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   double low = iLow(Symbol(),PERIOD_CURRENT,shift);
   double high = iHigh(Symbol(),PERIOD_CURRENT,shift);
   
   double body = MathAbs( close - open );
   double tail = MathMin(open, close) - low;
   double top_wick = high - MathMax(open, close);
   
   return top_wick>=(2.5*body) && body>=(2*tail);
}

bool IsMorningStar(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift);
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   double close2 = iClose(Symbol(),PERIOD_CURRENT,shift+1); 
   double open2 = iOpen(Symbol(),PERIOD_CURRENT,shift+1);
   double top2 = MathMax( close2, open2 );
   double close3 = iClose(Symbol(),PERIOD_CURRENT,shift+2);
   double open3 = iOpen(Symbol(),PERIOD_CURRENT,shift+2);
   double mid3 = (iHigh(Symbol(),PERIOD_CURRENT,shift+2) + iLow(Symbol(),PERIOD_CURRENT,shift+2))/2;
   
   return close>open && close3<open3 && close>mid3 && open>=top2 && close3>=top2;
}

bool IsEveningStar(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift);
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   double close2 = iClose(Symbol(),PERIOD_CURRENT,shift+1); 
   double open2 = iOpen(Symbol(),PERIOD_CURRENT,shift+1);
   double bottom2 = MathMin( close2, open2 );
   double close3 = iClose(Symbol(),PERIOD_CURRENT,shift+2);
   double open3 = iOpen(Symbol(),PERIOD_CURRENT,shift+2);
   double mid3 = (iHigh(Symbol(),PERIOD_CURRENT,shift+2) + iLow(Symbol(),PERIOD_CURRENT,shift+2))/2;
   
   return close<open && close3>open3 && close<mid3 && bottom2>=open && bottom2>=close3;
}

bool IsDoji(int shift){
   double close = iClose(Symbol(),PERIOD_CURRENT,shift);
   double open = iOpen(Symbol(),PERIOD_CURRENT,shift);
   double height = iHigh(Symbol(),PERIOD_CURRENT,shift) - iLow(Symbol(),PERIOD_CURRENT,shift);
   
   return MathAbs(close - open)<=(0.04*height);
}