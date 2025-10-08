//+------------------------------------------------------------------+
//|                                    HorizontalLineShortcut.mq4   |
//|                                          MT4 Horizontal Line    |
//|                                           水平線ショートカット  |
//+------------------------------------------------------------------+
#property copyright "MT4 Horizontal Line Shortcut"
#property link      ""
#property version   "1.00"
#property strict
#property indicator_chart_window

// 外部パラメータ（プロパティ）
extern color    LineColor = clrBlue;                    // 水平線の色
extern int      LineWidth = 1;                          // 水平線の太さ
extern ENUM_LINE_STYLE LineStyle = STYLE_SOLID;         // 水平線のスタイル
extern bool     ShowPrice = true;                       // 価格表示
extern bool     AutoNumbering = true;                   // 自動ナンバリング
extern string   LinePrefix = "Horizontal Line";         // ライン名のプレフィックス
extern string   ShortcutKey = "h";                      // ショートカットキー（半角英数字・記号）

// グローバル変数
bool isWaitingForClick = false;
int lineCounter = 1;
datetime lastBarTime = 0;
int shortcutKeyCode = 0;                                 // ショートカットキーのASCIIコード

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
    // ショートカットキーのASCIIコードを初期化
    InitializeShortcutKey();
    
    // 既存の水平線の数を取得してカウンターを設定
    if(AutoNumbering)
    {
        lineCounter = GetExistingHorizontalLinesCount() + 1;
    }
    
    // イベント有効化
    ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, false);
    ChartSetInteger(0, CHART_EVENT_OBJECT_CREATE, true);
    
    Print("水平線ショートカットインジケーターが開始されました");
    Print("使用方法: '" + ShortcutKey + "'キーを押してから、水平線を設置したい位置をクリックしてください");
    Print("ESCキーでキャンセルできます");
    
    return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                      |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    Comment("");
    Print("水平線ショートカットインジケーターが停止されました");
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
    // 新しいバーのチェック
    if(Time[0] != lastBarTime)
    {
        lastBarTime = Time[0];
        // 新しいバーで特別な処理が必要な場合はここに記述
    }
    
    return(rates_total);
}

//+------------------------------------------------------------------+
//| ChartEvent function                                              |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
    // キーイベント処理
    if(id == CHARTEVENT_KEYDOWN)
    {
        HandleKeyDown((int)lparam);
    }
    
    // マウスクリックイベント処理
    if(id == CHARTEVENT_CLICK)
    {
        HandleMouseClick((int)lparam, (int)dparam);
    }
    
    // オブジェクト作成イベント
    if(id == CHARTEVENT_OBJECT_CREATE)
    {
        HandleObjectCreate(sparam);
    }
}

//+------------------------------------------------------------------+
//| キーダウンイベント処理                                            |
//+------------------------------------------------------------------+
void HandleKeyDown(int keyCode)
{
    // 大文字を小文字に変換（大文字小文字を区別しない）
    int normalizedKeyCode = keyCode;
    if(keyCode >= 65 && keyCode <= 90) // A-Z
    {
        normalizedKeyCode = keyCode + 32; // 小文字に変換
    }
    
    // 設定されたショートカットキーが押された場合
    if(normalizedKeyCode == shortcutKeyCode)
    {
        isWaitingForClick = true;
        string message = "水平線設置モード: クリックして水平線を設置してください (ESCでキャンセル)";
        Comment(message);
        
        Print("水平線設置モードが有効になりました。チャート上をクリックしてください。");
    }
    // ESCキー（ASCIIコード 27）でキャンセル
    else if(keyCode == 27) // ESC
    {
        CancelWaitingMode();
    }
}

//+------------------------------------------------------------------+
//| マウスクリックイベント処理                                        |
//+------------------------------------------------------------------+
void HandleMouseClick(int x, int y)
{
    if(isWaitingForClick)
    {
        // クリック位置の価格を取得
        datetime time;
        double price;
        int subwindow;
        
        // 座標を時間と価格に変換
        if(ChartXYToTimePrice(0, x, y, subwindow, time, price))
        {
            CreateHorizontalLine(price);
            CancelWaitingMode();
        }
        else
        {
            Print("座標変換に失敗しました");
        }
    }
}

//+------------------------------------------------------------------+
//| オブジェクト作成イベント処理                                      |
//+------------------------------------------------------------------+
void HandleObjectCreate(string objectName)
{
    // 作成されたオブジェクトが水平線の場合の処理
    if(StringFind(objectName, LinePrefix) >= 0)
    {
        Print("水平線オブジェクトが作成されました: ", objectName);
    }
}

//+------------------------------------------------------------------+
//| 待機モードをキャンセル                                            |
//+------------------------------------------------------------------+
void CancelWaitingMode()
{
    isWaitingForClick = false;
    Comment("");
    Print("水平線設置モードがキャンセルされました。");
}

//+------------------------------------------------------------------+
//| 水平線を作成する関数                                              |
//+------------------------------------------------------------------+
void CreateHorizontalLine(double price)
{
    string objectName;
    
    if(AutoNumbering)
    {
        objectName = LinePrefix + " " + IntegerToString(lineCounter);
    }
    else
    {
        objectName = LinePrefix + " " + TimeToString(TimeCurrent(), TIME_SECONDS);
    }
    
    // 同名のオブジェクトが存在する場合は番号を調整
    while(ObjectFind(0, objectName) >= 0)
    {
        if(AutoNumbering)
        {
            lineCounter++;
            objectName = LinePrefix + " " + IntegerToString(lineCounter);
        }
        else
        {
            objectName = LinePrefix + " " + TimeToString(TimeCurrent(), TIME_SECONDS) + "_" + IntegerToString(MathRand());
            break;
        }
    }
    
    // 水平線を作成
    if(ObjectCreate(0, objectName, OBJ_HLINE, 0, 0, price))
    {
        // 水平線のプロパティを設定
        SetLineProperties(objectName, price);
        
        string message = StringFormat("水平線が作成されました: %s (価格: %s)", 
                                    objectName, 
                                    DoubleToString(price, _Digits));
        Print(message);
        
        if(AutoNumbering)
        {
            lineCounter++;
        }
        
        // チャートを再描画
        ChartRedraw(0);
    }
    else
    {
        string errorMessage = "水平線の作成に失敗しました: " + objectName;
        Print(errorMessage);
    }
}

//+------------------------------------------------------------------+
//| 水平線のプロパティを設定                                          |
//+------------------------------------------------------------------+
void SetLineProperties(string objectName, double price)
{
    ObjectSetInteger(0, objectName, OBJPROP_COLOR, LineColor);
    ObjectSetInteger(0, objectName, OBJPROP_WIDTH, LineWidth);
    ObjectSetInteger(0, objectName, OBJPROP_STYLE, LineStyle);
    ObjectSetInteger(0, objectName, OBJPROP_BACK, false);
    ObjectSetInteger(0, objectName, OBJPROP_SELECTABLE, true);
    ObjectSetInteger(0, objectName, OBJPROP_SELECTED, false);
    ObjectSetInteger(0, objectName, OBJPROP_HIDDEN, false);
    ObjectSetInteger(0, objectName, OBJPROP_ZORDER, 0);
    
    // 価格表示の設定
    if(ShowPrice)
    {
        string priceText = "価格: " + DoubleToString(price, _Digits);
        ObjectSetString(0, objectName, OBJPROP_TEXT, priceText);
    }
}

//+------------------------------------------------------------------+
//| 既存の水平線の数を取得する関数                                      |
//+------------------------------------------------------------------+
int GetExistingHorizontalLinesCount()
{
    int count = 0;
    int totalObjects = ObjectsTotal(ChartID());
    
    for(int i = 0; i < totalObjects; i++)
    {
        string objectName = ObjectName(0, i);
        if(StringFind(objectName, LinePrefix) >= 0 && 
           ObjectType(objectName) == OBJ_HLINE)
        {
            count++;
            
            // カウンター番号を抽出して最大値を更新
            if(AutoNumbering)
            {
                int spacePos = StringFind(objectName, " ");
                if(spacePos >= 0)
                {
                    string numberPart = StringSubstr(objectName, spacePos + 1);
                    int number = (int)StringToInteger(numberPart);
                    if(number >= lineCounter)
                    {
                        lineCounter = number + 1;
                    }
                }
            }
        }
    }
    
    return count;
}

//+------------------------------------------------------------------+
//| 全ての水平線を削除する関数（将来的な機能拡張用）                      |
//+------------------------------------------------------------------+
void DeleteAllHorizontalLines()
{
    int totalObjects = ObjectsTotal(ChartID());
    
    for(int i = totalObjects - 1; i >= 0; i--)
    {
        string objectName = ObjectName(0, i);
        if(StringFind(objectName, LinePrefix) >= 0 && 
           ObjectType(objectName) == OBJ_HLINE)
        {
            ObjectDelete(0, objectName);
        }
    }
    
    lineCounter = 1;
    ChartRedraw(0);
    Print("全ての水平線が削除されました");
}

//+------------------------------------------------------------------+
//| ショートカットキーを初期化する関数                                |
//+------------------------------------------------------------------+
void InitializeShortcutKey()
{
    // 入力されたキーが1文字でない場合はデフォルトの'h'を使用
    if(StringLen(ShortcutKey) != 1)
    {
        ShortcutKey = "h";
        Print("警告: ショートカットキーは1文字のみ有効です。デフォルトの'h'を使用します。");
    }
    
    // 文字のASCIIコードを取得
    shortcutKeyCode = StringGetCharacter(ShortcutKey, 0);
    
    // 大文字小文字を区別しないため、小文字のASCIIコードに統一
    if(shortcutKeyCode >= 65 && shortcutKeyCode <= 90) // A-Z
    {
        shortcutKeyCode = shortcutKeyCode + 32; // 小文字に変換
    }
    
    Print("ショートカットキー設定: '" + ShortcutKey + "' (ASCIIコード: " + IntegerToString(shortcutKeyCode) + ")");
}