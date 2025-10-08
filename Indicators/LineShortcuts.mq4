//+------------------------------------------------------------------+
//|                                        LineShortcuts.mq4        |
//|                                     MT4 Line Drawing Shortcuts  |
//|                                    水平線・垂直線ショートカット  |
//+------------------------------------------------------------------+
#property copyright "MT4 Line Drawing Shortcuts"
#property link      ""
#property version   "1.00"
#property strict
#property indicator_chart_window

// 外部パラメータ（プロパティ）
extern color    HorizontalLineColor = clrBlue;          // 水平線の色
extern int      HorizontalLineWidth = 1;                // 水平線の太さ
extern ENUM_LINE_STYLE HorizontalLineStyle = STYLE_SOLID; // 水平線のスタイル
extern bool     ShowPrice = true;                       // 価格表示
extern string   HorizontalLinePrefix = "Horizontal Line"; // 水平線名のプレフィックス
extern string   HorizontalShortcutKey = "h";            // 水平線ショートカットキー

extern color    VerticalLineColor = clrRed;             // 垂直線の色
extern int      VerticalLineWidth = 1;                  // 垂直線の太さ
extern ENUM_LINE_STYLE VerticalLineStyle = STYLE_SOLID; // 垂直線のスタイル
extern bool     ShowTime = true;                        // 時刻表示
extern string   VerticalLinePrefix = "Vertical Line";   // 垂直線名のプレフィックス
extern string   VerticalShortcutKey = "v";              // 垂直線ショートカットキー

extern color    TrendLineColor = clrGreen;              // トレンドラインの色
extern int      TrendLineWidth = 1;                     // トレンドラインの太さ
extern ENUM_LINE_STYLE TrendLineStyle = STYLE_SOLID;    // トレンドラインのスタイル
extern bool     ExtendTrendLine = false;                // トレンドラインの延長
extern string   TrendLinePrefix = "Trend Line";         // トレンドライン名のプレフィックス
extern string   TrendShortcutKey = "t";                // トレンドラインショートカットキー

extern color    FibonacciColor = clrGoldenrod;          // フィボナッチリトレースメントの色
extern int      FibonacciWidth = 1;                     // フィボナッチリトレースメントの太さ
extern ENUM_LINE_STYLE FibonacciStyle = STYLE_SOLID;    // フィボナッチリトレースメントのスタイル
extern string   FibonacciPrefix = "Fibonacci Retracement"; // フィボナッチ名のプレフィックス
extern string   FibonacciShortcutKey = "r";             // フィボナッチショートカットキー
extern string   FibonacciLevels = "0,23.6,38.2,50,61.8,100,127.2,161.8"; // フィボナッチレベル（コンマ区切り）

extern color    FibonacciExpansionColor = clrOrange;     // フィボナッチエクスパンションの色
extern int      FibonacciExpansionWidth = 1;            // フィボナッチエクスパンションの太さ
extern ENUM_LINE_STYLE FibonacciExpansionStyle = STYLE_SOLID; // フィボナッチエクスパンションのスタイル
extern string   FibonacciExpansionPrefix = "Fibonacci Expansion"; // フィボナッチエクスパンション名のプレフィックス
extern string   FibonacciExpansionShortcutKey = "e";    // フィボナッチエクスパンションショートカットキー
extern string   FibonacciExpansionLevels = "61.8,100,161.8,127.2"; // フィボナッチエクスパンションレベル（コンマ区切り）

extern bool     AutoNumbering = true;                   // 自動ナンバリング

// グローバル変数
bool isWaitingForClick = false;
int horizontalLineCounter = 1;
int verticalLineCounter = 1;
int trendLineCounter = 1;
int fibonacciCounter = 1;
int fibonacciExpansionCounter = 1;
datetime lastBarTime = 0;
int horizontalKeyCode = 0;                               // 水平線ショートカットキーのASCIIコード
int verticalKeyCode = 0;                                 // 垂直線ショートカットキーのASCIIコード
int trendKeyCode = 0;                                    // トレンドラインショートカットキーのASCIIコード
int fibonacciKeyCode = 0;                                // フィボナッチショートカットキーのASCIIコード
int fibonacciExpansionKeyCode = 0;                       // フィボナッチエクスパンションショートカットキーのASCIIコード
int currentMode = 0;                                     // 0=なし, 1=水平線, 2=垂直線, 3=トレンドライン, 4=フィボナッチ, 5=フィボナッチエクスパンション
int trendLineClickCount = 0;                             // トレンドラインのクリック回数
datetime trendStartTime = 0;                             // トレンドラインの開始時刻
double trendStartPrice = 0;                              // トレンドラインの開始価格
int fibonacciClickCount = 0;                             // フィボナッチのクリック回数
datetime fibonacciStartTime = 0;                         // フィボナッチの開始時刻
double fibonacciStartPrice = 0;                          // フィボナッチの開始価格
int fibonacciExpansionClickCount = 0;                    // フィボナッチエクスパンションのクリック回数
datetime fibonacciExpansionTime1 = 0;                    // フィボナッチエクスパンションの第1点時刻
double fibonacciExpansionPrice1 = 0;                     // フィボナッチエクスパンションの第1点価格
datetime fibonacciExpansionTime2 = 0;                    // フィボナッチエクスパンションの第2点時刻
double fibonacciExpansionPrice2 = 0;                     // フィボナッチエクスパンションの第2点価格
string previewLineName = "__TrendLinePreview__";         // プレビューラインの名前
string fibPreviewName = "__FibonacciPreview__";          // フィボナッチプレビューの名前
string fibExpansionPreviewName = "__FibonacciExpansionPreview__"; // フィボナッチエクスパンションプレビューの名前
string horizontalPreviewName = "__HorizontalLinePreview__"; // 水平線プレビューの名前
string verticalPreviewName = "__VerticalLinePreview__";   // 垂直線プレビューの名前

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
    // ショートカットキーのASCIIコードを初期化
    InitializeShortcutKeys();
    
    // 既存のラインの数を取得してカウンターを設定
    if(AutoNumbering)
    {
        horizontalLineCounter = GetExistingLinesCount(HorizontalLinePrefix, OBJ_HLINE) + 1;
        verticalLineCounter = GetExistingLinesCount(VerticalLinePrefix, OBJ_VLINE) + 1;
        trendLineCounter = GetExistingLinesCount(TrendLinePrefix, OBJ_TREND) + 1;
        fibonacciCounter = GetExistingLinesCount(FibonacciPrefix, OBJ_FIBO) + 1;
        fibonacciExpansionCounter = GetExistingLinesCount(FibonacciExpansionPrefix, OBJ_EXPANSION) + 1;
    }
    
    // イベント有効化
    ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, false);       // 初期状態では無効
    ChartSetInteger(0, CHART_EVENT_OBJECT_CREATE, true);
    
    Print("ラインショートカットインジケーターが開始されました");
    Print("使用方法:");
    Print("  '" + HorizontalShortcutKey + "'キー → 水平線設置モード");
    Print("  '" + VerticalShortcutKey + "'キー → 垂直線設置モード");
    Print("  '" + TrendShortcutKey + "'キー → トレンドライン設置モード（２クリック）");
    Print("  '" + FibonacciShortcutKey + "'キー → フィボナッチリトレースメント（２クリック）");
    Print("  '" + FibonacciExpansionShortcutKey + "'キー → フィボナッチエクスパンション（３クリック）");
    Print("  ESCキー → キャンセル");
    
    return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                      |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    // プレビューラインを削除
    DeletePreviewLine();
    DeleteFibonacciPreview();
    DeleteFibonacciExpansionPreview();
    DeleteHorizontalLinePreview();
    DeleteVerticalLinePreview();
    Comment("");
    Print("ラインショートカットインジケーターが停止されました");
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
    
    // マウス移動イベント処理（トレンドラインプレビュー用）
    if(id == CHARTEVENT_MOUSE_MOVE)
    {
        HandleMouseMove((int)lparam, (int)dparam);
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
    
    // 水平線ショートカットキーが押された場合
    if(normalizedKeyCode == horizontalKeyCode)
    {
        isWaitingForClick = true;
        currentMode = 1; // 水平線モード
        ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true); // マウス移動イベントを有効化
        string message = "水平線設置モード: クリックして水平線を設置してください (ESCでキャンセル)";
        Comment(message);
        Print("水平線設置モードが有効になりました。");
    }
    // 垂直線ショートカットキーが押された場合
    else if(normalizedKeyCode == verticalKeyCode)
    {
        isWaitingForClick = true;
        currentMode = 2; // 垂直線モード
        ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true); // マウス移動イベントを有効化
        string message = "垂直線設置モード: クリックして垂直線を設置してください (ESCでキャンセル)";
        Comment(message);
        Print("垂直線設置モードが有効になりました。");
    }
    // トレンドラインショートカットキーが押された場合
    else if(normalizedKeyCode == trendKeyCode)
    {
        isWaitingForClick = true;
        currentMode = 3; // トレンドラインモード
        trendLineClickCount = 0; // クリックカウントをリセット
        ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true); // マウス移動イベントを有効化
        string message = "トレンドライン設置モード: 始点をクリックしてください (ESCでキャンセル)";
        Comment(message);
        Print("トレンドライン設置モードが有効になりました。始点をクリックしてください。");
    }
    // フィボナッチショートカットキーが押された場合
    else if(normalizedKeyCode == fibonacciKeyCode)
    {
        isWaitingForClick = true;
        currentMode = 4; // フィボナッチモード
        fibonacciClickCount = 0; // クリックカウントをリセット
        ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true); // マウス移動イベントを有効化
        string message = "フィボナッチリトレースメント設置モード: 始点をクリックしてください (ESCでキャンセル)";
        Comment(message);
        Print("フィボナッチリトレースメント設置モードが有効になりました。始点をクリックしてください。");
    }
    // フィボナッチエクスパンションショートカットキーが押された場合
    else if(normalizedKeyCode == fibonacciExpansionKeyCode)
    {
        isWaitingForClick = true;
        currentMode = 5; // フィボナッチエクスパンションモード
        fibonacciExpansionClickCount = 0; // クリックカウントをリセット
        ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, true); // マウス移動イベントを有効化
        string message = "フィボナッチエクスパンション設置モード: 第1点（始点）をクリックしてください (ESCでキャンセル)";
        Comment(message);
        Print("フィボナッチエクスパンション設置モードが有効になりました。第1点をクリックしてください。");
    }
    // ESCキー（ASCIIコード 27）でキャンセル
    else if(keyCode == 27) // ESC
    {
        isWaitingForClick = false;
        currentMode = 0;
        trendLineClickCount = 0;
        fibonacciClickCount = 0;
        fibonacciExpansionClickCount = 0;
        DeletePreviewLine(); // プレビューラインを削除
        DeleteFibonacciPreview(); // フィボナッチプレビューを削除
        DeleteFibonacciExpansionPreview(); // フィボナッチエクスパンションプレビューを削除
        DeleteHorizontalLinePreview(); // 水平線プレビューを削除
        DeleteVerticalLinePreview(); // 垂直線プレビューを削除
        ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, false); // マウス移動イベントを無効化
        Comment("");
        Print("ライン設置モードがキャンセルされました");
    }
}

//+------------------------------------------------------------------+
//| マウスクリックイベント処理                                        |
//+------------------------------------------------------------------+
void HandleMouseClick(int x, int y)
{
    if(isWaitingForClick)
    {
        // クリック位置の座標を取得
        datetime time;
        double price;
        int subwindow;
        
        // 座標を時間と価格に変換
        if(ChartXYToTimePrice(0, x, y, subwindow, time, price))
        {
            if(currentMode == 1) // 水平線モード
            {
                DeleteHorizontalLinePreview(); // プレビューを削除
                CreateHorizontalLine(price);
                CancelWaitingMode();
            }
            else if(currentMode == 2) // 垂直線モード
            {
                DeleteVerticalLinePreview(); // プレビューを削除
                CreateVerticalLine(time);
                CancelWaitingMode();
            }
            else if(currentMode == 3) // トレンドラインモード
            {
                if(trendLineClickCount == 0) // 1クリック目（始点）
                {
                    trendStartTime = time;
                    trendStartPrice = price;
                    trendLineClickCount = 1;
                    CreatePreviewLine(trendStartTime, trendStartPrice, time, price); // プレビューライン作成
                    string message = "トレンドライン設置モード: 終点をクリックしてください (ESCでキャンセル)";
                    Comment(message);
                    Print("始点が設定されました。終点をクリックしてください。");
                }
                else if(trendLineClickCount == 1) // 2クリック目（終点）
                {
                    DeletePreviewLine(); // プレビューラインを削除
                    CreateTrendLine(trendStartTime, trendStartPrice, time, price);
                    CancelWaitingMode();
                }
            }
            else if(currentMode == 4) // フィボナッチモード
            {
                if(fibonacciClickCount == 0) // 1クリック目（始点）
                {
                    fibonacciStartTime = time;
                    fibonacciStartPrice = price;
                    fibonacciClickCount = 1;
                    CreateFibonacciPreview(fibonacciStartTime, fibonacciStartPrice, time, price); // フィボナッチプレビュー作成
                    string message = "フィボナッチリトレースメント: 終点をクリックしてください (ESCでキャンセル)";
                    Comment(message);
                    Print("フィボナッチの始点が設定されました。終点をクリックしてください。");
                }
                else if(fibonacciClickCount == 1) // 2クリック目（終点）
                {
                    DeleteFibonacciPreview(); // フィボナッチプレビューを削除
                    CreateFibonacciRetracement(fibonacciStartTime, fibonacciStartPrice, time, price);
                    CancelWaitingMode();
                }
            }
            else if(currentMode == 5) // フィボナッチエクスパンションモード
            {
                if(fibonacciExpansionClickCount == 0) // 1クリック目（第1点）
                {
                    fibonacciExpansionTime1 = time;
                    fibonacciExpansionPrice1 = price;
                    fibonacciExpansionClickCount = 1;
                    CreatePreviewLine(fibonacciExpansionTime1, fibonacciExpansionPrice1, time, price); // プレビューライン作成
                    string message = "フィボナッチエクスパンション: 第2点（中間点）をクリックしてください (ESCでキャンセル)";
                    Comment(message);
                    Print("フィボナッチエクスパンションの第1点が設定されました。第2点（中間点）をクリックしてください。");
                }
                else if(fibonacciExpansionClickCount == 1) // 2クリック目（第2点）
                {
                    fibonacciExpansionTime2 = time;
                    fibonacciExpansionPrice2 = price;
                    fibonacciExpansionClickCount = 2;
                    DeletePreviewLine(); // トレンドラインプレビューを削除
                    CreateFibonacciExpansionPreview(fibonacciExpansionTime1, fibonacciExpansionPrice1, fibonacciExpansionTime2, fibonacciExpansionPrice2, time, price); // フィボナッチエクスパンションプレビュー作成
                    string message = "フィボナッチエクスパンション: 第3点（終点）をクリックしてください (ESCでキャンセル)";
                    Comment(message);
                    Print("フィボナッチエクスパンションの第2点が設定されました。第3点（終点）をクリックしてください。");
                }
                else if(fibonacciExpansionClickCount == 2) // 3クリック目（第3点）
                {
                    DeleteFibonacciExpansionPreview(); // フィボナッチエクスパンションプレビューを削除
                    CreateFibonacciExpansion(fibonacciExpansionTime1, fibonacciExpansionPrice1, fibonacciExpansionTime2, fibonacciExpansionPrice2, time, price);
                    CancelWaitingMode();
                }
            }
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
    // 作成されたオブジェクトがラインの場合の処理
    if(StringFind(objectName, HorizontalLinePrefix) >= 0 || 
       StringFind(objectName, VerticalLinePrefix) >= 0)
    {
        Print("ラインオブジェクトが作成されました: ", objectName);
    }
}

//+------------------------------------------------------------------+
//| 待機モードをキャンセル                                            |
//+------------------------------------------------------------------+
void CancelWaitingMode()
{
    isWaitingForClick = false;
    currentMode = 0;
    trendLineClickCount = 0;
    fibonacciClickCount = 0;
    fibonacciExpansionClickCount = 0;
    trendStartTime = 0;
    trendStartPrice = 0;
    fibonacciStartTime = 0;
    fibonacciStartPrice = 0;
    fibonacciExpansionTime1 = 0;
    fibonacciExpansionPrice1 = 0;
    fibonacciExpansionTime2 = 0;
    fibonacciExpansionPrice2 = 0;
    ChartSetInteger(0, CHART_EVENT_MOUSE_MOVE, false); // マウス移動イベントを無効化
    DeletePreviewLine(); // プレビューラインを削除
    DeleteFibonacciPreview(); // フィボナッチプレビューを削除
    DeleteFibonacciExpansionPreview(); // フィボナッチエクスパンションプレビューを削除
    DeleteHorizontalLinePreview(); // 水平線プレビューを削除
    DeleteVerticalLinePreview(); // 垂直線プレビューを削除
    Comment("");
    Print("ライン設置モードがキャンセルされました。");
}

//+------------------------------------------------------------------+
//| マウス移動イベント処理                                            |
//+------------------------------------------------------------------+
void HandleMouseMove(int x, int y)
{
    datetime mouseTime;
    double mousePrice;
    int subwindow;
    
    // 座標を時間と価格に変換
    if(ChartXYToTimePrice(0, x, y, subwindow, mouseTime, mousePrice))
    {
        // 水平線モードのプレビュー処理
        if(currentMode == 1)
        {
            UpdateHorizontalLinePreview(mousePrice);
        }
        // 垂直線モードのプレビュー処理
        else if(currentMode == 2)
        {
            UpdateVerticalLinePreview(mouseTime);
        }
        // トレンドラインモードで1点目がクリック済みの場合のプレビュー処理
        else if(currentMode == 3 && trendLineClickCount == 1)
        {
            UpdatePreviewLine(trendStartTime, trendStartPrice, mouseTime, mousePrice);
        }
        // フィボナッチモードで1点目がクリック済みの場合のプレビュー処理
        else if(currentMode == 4 && fibonacciClickCount == 1)
        {
            UpdateFibonacciPreview(fibonacciStartTime, fibonacciStartPrice, mouseTime, mousePrice);
        }
        // フィボナッチエクスパンションモードのプレビュー処理
        else if(currentMode == 5)
        {
            if(fibonacciExpansionClickCount == 1) // 1点目クリック後：第2点までのトレンドラインプレビュー
            {
                UpdatePreviewLine(fibonacciExpansionTime1, fibonacciExpansionPrice1, mouseTime, mousePrice);
            }
            else if(fibonacciExpansionClickCount == 2) // 2点目クリック後：フィボナッチエクスパンションプレビュー
            {
                UpdateFibonacciExpansionPreview(fibonacciExpansionTime1, fibonacciExpansionPrice1, fibonacciExpansionTime2, fibonacciExpansionPrice2, mouseTime, mousePrice);
            }
        }
    }
}

//+------------------------------------------------------------------+
//| プレビューラインを作成する関数                                    |
//+------------------------------------------------------------------+
void CreatePreviewLine(datetime startTime, double startPrice, datetime endTime, double endPrice)
{
    // 既存のプレビューラインがあれば削除
    DeletePreviewLine();
    
    // プレビューラインを作成
    if(ObjectCreate(0, previewLineName, OBJ_TREND, 0, startTime, startPrice, endTime, endPrice))
    {
        // プレビューラインのプロパティを設定（半透明の緑色）
        ObjectSetInteger(0, previewLineName, OBJPROP_COLOR, clrLimeGreen);
        ObjectSetInteger(0, previewLineName, OBJPROP_WIDTH, 1);
        ObjectSetInteger(0, previewLineName, OBJPROP_STYLE, STYLE_DOT);
        ObjectSetInteger(0, previewLineName, OBJPROP_BACK, false);
        ObjectSetInteger(0, previewLineName, OBJPROP_SELECTABLE, false);
        ObjectSetInteger(0, previewLineName, OBJPROP_SELECTED, false);
        ObjectSetInteger(0, previewLineName, OBJPROP_HIDDEN, true);
        ObjectSetInteger(0, previewLineName, OBJPROP_ZORDER, 1);
        ObjectSetInteger(0, previewLineName, OBJPROP_RAY_LEFT, false);
        ObjectSetInteger(0, previewLineName, OBJPROP_RAY_RIGHT, false);
        
        // チャートを再描画
        ChartRedraw(0);
    }
}

//+------------------------------------------------------------------+
//| プレビューラインを更新する関数                                    |
//+------------------------------------------------------------------+
void UpdatePreviewLine(datetime startTime, double startPrice, datetime endTime, double endPrice)
{
    if(ObjectFind(0, previewLineName) >= 0)
    {
        ObjectMove(0, previewLineName, 0, startTime, startPrice);
        ObjectMove(0, previewLineName, 1, endTime, endPrice);
        ChartRedraw(0);
    }
    else
    {
        // プレビューラインが存在しない場合は新規作成
        CreatePreviewLine(startTime, startPrice, endTime, endPrice);
    }
}

//+------------------------------------------------------------------+
//| プレビューラインを削除する関数                                    |
//+------------------------------------------------------------------+
void DeletePreviewLine()
{
    if(ObjectFind(0, previewLineName) >= 0)
    {
        ObjectDelete(0, previewLineName);
        ChartRedraw(0);
    }
}

//+------------------------------------------------------------------+
//| 水平線プレビューを作成する関数                                    |
//+------------------------------------------------------------------+
void CreateHorizontalLinePreview(double price)
{
    // 既存のプレビューがあれば削除
    DeleteHorizontalLinePreview();
    
    // プレビュー水平線を作成
    if(ObjectCreate(0, horizontalPreviewName, OBJ_HLINE, 0, 0, price))
    {
        // プレビュー水平線のプロパティを設定（半透明）
        ObjectSetInteger(0, horizontalPreviewName, OBJPROP_COLOR, clrLightBlue);
        ObjectSetInteger(0, horizontalPreviewName, OBJPROP_WIDTH, 1);
        ObjectSetInteger(0, horizontalPreviewName, OBJPROP_STYLE, STYLE_DOT);
        ObjectSetInteger(0, horizontalPreviewName, OBJPROP_BACK, false);
        ObjectSetInteger(0, horizontalPreviewName, OBJPROP_SELECTABLE, false);
        ObjectSetInteger(0, horizontalPreviewName, OBJPROP_SELECTED, false);
        ObjectSetInteger(0, horizontalPreviewName, OBJPROP_HIDDEN, true);
        ObjectSetInteger(0, horizontalPreviewName, OBJPROP_ZORDER, 1);
        
        // チャートを再描画
        ChartRedraw(0);
    }
}

//+------------------------------------------------------------------+
//| 水平線プレビューを更新する関数                                    |
//+------------------------------------------------------------------+
void UpdateHorizontalLinePreview(double price)
{
    if(ObjectFind(0, horizontalPreviewName) >= 0)
    {
        ObjectMove(0, horizontalPreviewName, 0, 0, price);
        ChartRedraw(0);
    }
    else
    {
        CreateHorizontalLinePreview(price);
    }
}

//+------------------------------------------------------------------+
//| 水平線プレビューを削除する関数                                    |
//+------------------------------------------------------------------+
void DeleteHorizontalLinePreview()
{
    if(ObjectFind(0, horizontalPreviewName) >= 0)
    {
        ObjectDelete(0, horizontalPreviewName);
        ChartRedraw(0);
    }
}

//+------------------------------------------------------------------+
//| 垂直線プレビューを作成する関数                                    |
//+------------------------------------------------------------------+
void CreateVerticalLinePreview(datetime time)
{
    // 既存のプレビューがあれば削除
    DeleteVerticalLinePreview();
    
    // プレビュー垂直線を作成
    if(ObjectCreate(0, verticalPreviewName, OBJ_VLINE, 0, time, 0))
    {
        // プレビュー垂直線のプロパティを設定（半透明）
        ObjectSetInteger(0, verticalPreviewName, OBJPROP_COLOR, clrLightCoral);
        ObjectSetInteger(0, verticalPreviewName, OBJPROP_WIDTH, 1);
        ObjectSetInteger(0, verticalPreviewName, OBJPROP_STYLE, STYLE_DOT);
        ObjectSetInteger(0, verticalPreviewName, OBJPROP_BACK, false);
        ObjectSetInteger(0, verticalPreviewName, OBJPROP_SELECTABLE, false);
        ObjectSetInteger(0, verticalPreviewName, OBJPROP_SELECTED, false);
        ObjectSetInteger(0, verticalPreviewName, OBJPROP_HIDDEN, true);
        ObjectSetInteger(0, verticalPreviewName, OBJPROP_ZORDER, 1);
        
        // チャートを再描画
        ChartRedraw(0);
    }
}

//+------------------------------------------------------------------+
//| 垂直線プレビューを更新する関数                                    |
//+------------------------------------------------------------------+
void UpdateVerticalLinePreview(datetime time)
{
    if(ObjectFind(0, verticalPreviewName) >= 0)
    {
        ObjectMove(0, verticalPreviewName, 0, time, 0);
        ChartRedraw(0);
    }
    else
    {
        CreateVerticalLinePreview(time);
    }
}

//+------------------------------------------------------------------+
//| 垂直線プレビューを削除する関数                                    |
//+------------------------------------------------------------------+
void DeleteVerticalLinePreview()
{
    if(ObjectFind(0, verticalPreviewName) >= 0)
    {
        ObjectDelete(0, verticalPreviewName);
        ChartRedraw(0);
    }
}

//+------------------------------------------------------------------+
//| 水平線を作成する関数                                              |
//+------------------------------------------------------------------+
void CreateHorizontalLine(double price)
{
    string objectName;
    
    if(AutoNumbering)
    {
        objectName = HorizontalLinePrefix + " " + IntegerToString(horizontalLineCounter);
    }
    else
    {
        objectName = HorizontalLinePrefix + " " + TimeToString(TimeCurrent(), TIME_SECONDS);
    }
    
    // 同名のオブジェクトが存在する場合は番号を調整
    while(ObjectFind(0, objectName) >= 0)
    {
        if(AutoNumbering)
        {
            horizontalLineCounter++;
            objectName = HorizontalLinePrefix + " " + IntegerToString(horizontalLineCounter);
        }
        else
        {
            objectName = HorizontalLinePrefix + " " + TimeToString(TimeCurrent(), TIME_SECONDS) + "_" + IntegerToString(MathRand());
            break;
        }
    }
    
    // 水平線を作成
    if(ObjectCreate(0, objectName, OBJ_HLINE, 0, 0, price))
    {
        // 水平線のプロパティを設定
        SetHorizontalLineProperties(objectName, price);
        
        string message = StringFormat("水平線が作成されました: %s (価格: %s)", 
                                    objectName, 
                                    DoubleToString(price, _Digits));
        Print(message);
        
        if(AutoNumbering)
        {
            horizontalLineCounter++;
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
//| 垂直線を作成する関数                                              |
//+------------------------------------------------------------------+
void CreateVerticalLine(datetime time)
{
    string objectName;
    
    if(AutoNumbering)
    {
        objectName = VerticalLinePrefix + " " + IntegerToString(verticalLineCounter);
    }
    else
    {
        objectName = VerticalLinePrefix + " " + TimeToString(TimeCurrent(), TIME_SECONDS);
    }
    
    // 同名のオブジェクトが存在する場合は番号を調整
    while(ObjectFind(0, objectName) >= 0)
    {
        if(AutoNumbering)
        {
            verticalLineCounter++;
            objectName = VerticalLinePrefix + " " + IntegerToString(verticalLineCounter);
        }
        else
        {
            objectName = VerticalLinePrefix + " " + TimeToString(TimeCurrent(), TIME_SECONDS) + "_" + IntegerToString(MathRand());
            break;
        }
    }
    
    // 垂直線を作成
    if(ObjectCreate(0, objectName, OBJ_VLINE, 0, time, 0))
    {
        // 垂直線のプロパティを設定
        SetVerticalLineProperties(objectName, time);
        
        string message = StringFormat("垂直線が作成されました: %s (時刻: %s)", 
                                    objectName, 
                                    TimeToString(time, TIME_DATE|TIME_MINUTES));
        Print(message);
        
        if(AutoNumbering)
        {
            verticalLineCounter++;
        }
        
        // チャートを再描画
        ChartRedraw(0);
    }
    else
    {
        string errorMessage = "垂直線の作成に失敗しました: " + objectName;
        Print(errorMessage);
    }
}

//+------------------------------------------------------------------+
//| トレンドラインを作成する関数                                      |
//+------------------------------------------------------------------+
void CreateTrendLine(datetime startTime, double startPrice, datetime endTime, double endPrice)
{
    string objectName;
    
    if(AutoNumbering)
    {
        objectName = TrendLinePrefix + " " + IntegerToString(trendLineCounter);
    }
    else
    {
        objectName = TrendLinePrefix + " " + TimeToString(TimeCurrent(), TIME_SECONDS);
    }
    
    // 同名のオブジェクトが存在する場合は番号を調整
    while(ObjectFind(0, objectName) >= 0)
    {
        if(AutoNumbering)
        {
            trendLineCounter++;
            objectName = TrendLinePrefix + " " + IntegerToString(trendLineCounter);
        }
        else
        {
            objectName = TrendLinePrefix + " " + TimeToString(TimeCurrent(), TIME_SECONDS) + "_" + IntegerToString(MathRand());
            break;
        }
    }
    
    // トレンドラインを作成
    if(ObjectCreate(0, objectName, OBJ_TREND, 0, startTime, startPrice, endTime, endPrice))
    {
        // トレンドラインのプロパティを設定
        SetTrendLineProperties(objectName, startTime, startPrice, endTime, endPrice);
        
        string message = StringFormat("トレンドラインが作成されました: %s (始点: %s %.5f, 終点: %s %.5f)", 
                                    objectName,
                                    TimeToString(startTime, TIME_DATE|TIME_MINUTES), startPrice,
                                    TimeToString(endTime, TIME_DATE|TIME_MINUTES), endPrice);
        Print(message);
        
        if(AutoNumbering)
        {
            trendLineCounter++;
        }
        
        // チャートを再描画
        ChartRedraw(0);
    }
    else
    {
        string errorMessage = "トレンドラインの作成に失敗しました: " + objectName;
        Print(errorMessage);
    }
}

//+------------------------------------------------------------------+
//| 水平線のプロパティを設定                                          |
//+------------------------------------------------------------------+
void SetHorizontalLineProperties(string objectName, double price)
{
    ObjectSetInteger(0, objectName, OBJPROP_COLOR, HorizontalLineColor);
    ObjectSetInteger(0, objectName, OBJPROP_WIDTH, HorizontalLineWidth);
    ObjectSetInteger(0, objectName, OBJPROP_STYLE, HorizontalLineStyle);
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
//| 垂直線のプロパティを設定                                          |
//+------------------------------------------------------------------+
void SetVerticalLineProperties(string objectName, datetime time)
{
    ObjectSetInteger(0, objectName, OBJPROP_COLOR, VerticalLineColor);
    ObjectSetInteger(0, objectName, OBJPROP_WIDTH, VerticalLineWidth);
    ObjectSetInteger(0, objectName, OBJPROP_STYLE, VerticalLineStyle);
    ObjectSetInteger(0, objectName, OBJPROP_BACK, false);
    ObjectSetInteger(0, objectName, OBJPROP_SELECTABLE, true);
    ObjectSetInteger(0, objectName, OBJPROP_SELECTED, false);
    ObjectSetInteger(0, objectName, OBJPROP_HIDDEN, false);
    ObjectSetInteger(0, objectName, OBJPROP_ZORDER, 0);
    
    // 時刻表示の設定
    if(ShowTime)
    {
        string timeText = "時刻: " + TimeToString(time, TIME_DATE|TIME_MINUTES);
        ObjectSetString(0, objectName, OBJPROP_TEXT, timeText);
    }
}

//+------------------------------------------------------------------+
//| トレンドラインのプロパティを設定                                  |
//+------------------------------------------------------------------+
void SetTrendLineProperties(string objectName, datetime startTime, double startPrice, datetime endTime, double endPrice)
{
    ObjectSetInteger(0, objectName, OBJPROP_COLOR, TrendLineColor);
    ObjectSetInteger(0, objectName, OBJPROP_WIDTH, TrendLineWidth);
    ObjectSetInteger(0, objectName, OBJPROP_STYLE, TrendLineStyle);
    ObjectSetInteger(0, objectName, OBJPROP_BACK, false);
    ObjectSetInteger(0, objectName, OBJPROP_SELECTABLE, true);
    ObjectSetInteger(0, objectName, OBJPROP_SELECTED, false);
    ObjectSetInteger(0, objectName, OBJPROP_HIDDEN, false);
    ObjectSetInteger(0, objectName, OBJPROP_ZORDER, 0);
    ObjectSetInteger(0, objectName, OBJPROP_RAY_LEFT, false);
    ObjectSetInteger(0, objectName, OBJPROP_RAY_RIGHT, ExtendTrendLine);
    
    // 始点と終点の情報をテキストとして設定
    string trendText = StringFormat("始点: %s %.5f, 終点: %s %.5f", 
                                   TimeToString(startTime, TIME_DATE|TIME_MINUTES), startPrice,
                                   TimeToString(endTime, TIME_DATE|TIME_MINUTES), endPrice);
    ObjectSetString(0, objectName, OBJPROP_TEXT, trendText);
}

//+------------------------------------------------------------------+
//| 既存のラインの数を取得する関数                                      |
//+------------------------------------------------------------------+
int GetExistingLinesCount(string prefix, int objectType)
{
    int count = 0;
    int totalObjects = ObjectsTotal(ChartID());
    
    for(int i = 0; i < totalObjects; i++)
    {
        string objectName = ObjectName(0, i);
        if(StringFind(objectName, prefix) >= 0 && 
           ObjectType(objectName) == objectType)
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
                    
                    if(objectType == OBJ_HLINE && number >= horizontalLineCounter)
                    {
                        horizontalLineCounter = number + 1;
                    }
                    else if(objectType == OBJ_VLINE && number >= verticalLineCounter)
                    {
                        verticalLineCounter = number + 1;
                    }
                    else if(objectType == OBJ_TREND && number >= trendLineCounter)
                    {
                        trendLineCounter = number + 1;
                    }
                    else if(objectType == OBJ_FIBO && number >= fibonacciCounter)
                    {
                        fibonacciCounter = number + 1;
                    }
                    else if(objectType == OBJ_EXPANSION && number >= fibonacciExpansionCounter)
                    {
                        fibonacciExpansionCounter = number + 1;
                    }
                }
            }
        }
    }
    
    return count;
}

//+------------------------------------------------------------------+
//| 全てのラインを削除する関数（将来的な機能拡張用）                      |
//+------------------------------------------------------------------+
void DeleteAllLines()
{
    int totalObjects = ObjectsTotal(ChartID());
    
    for(int i = totalObjects - 1; i >= 0; i--)
    {
        string objectName = ObjectName(0, i);
        if((StringFind(objectName, HorizontalLinePrefix) >= 0 && ObjectType(objectName) == OBJ_HLINE) ||
           (StringFind(objectName, VerticalLinePrefix) >= 0 && ObjectType(objectName) == OBJ_VLINE) ||
           (StringFind(objectName, TrendLinePrefix) >= 0 && ObjectType(objectName) == OBJ_TREND))
        {
            ObjectDelete(0, objectName);
        }
    }
    
    horizontalLineCounter = 1;
    verticalLineCounter = 1;
    trendLineCounter = 1;
    ChartRedraw(0);
    Print("全てのラインが削除されました");
}

//+------------------------------------------------------------------+
//| ショートカットキーを初期化する関数                                |
//+------------------------------------------------------------------+
void InitializeShortcutKeys()
{
    // 水平線ショートカットキーの初期化
    if(StringLen(HorizontalShortcutKey) != 1)
    {
        HorizontalShortcutKey = "h";
        Print("警告: 水平線ショートカットキーは1文字のみ有効です。デフォルトの'h'を使用します。");
    }
    horizontalKeyCode = StringGetCharacter(HorizontalShortcutKey, 0);
    if(horizontalKeyCode >= 65 && horizontalKeyCode <= 90) // A-Z
    {
        horizontalKeyCode = horizontalKeyCode + 32; // 小文字に変換
    }
    
    // 垂直線ショートカットキーの初期化
    if(StringLen(VerticalShortcutKey) != 1)
    {
        VerticalShortcutKey = "v";
        Print("警告: 垂直線ショートカットキーは1文字のみ有効です。デフォルトの'v'を使用します。");
    }
    verticalKeyCode = StringGetCharacter(VerticalShortcutKey, 0);
    if(verticalKeyCode >= 65 && verticalKeyCode <= 90) // A-Z
    {
        verticalKeyCode = verticalKeyCode + 32; // 小文字に変換
    }
    
    // トレンドラインショートカットキーの初期化
    if(StringLen(TrendShortcutKey) != 1)
    {
        TrendShortcutKey = "t";
        Print("警告: トレンドラインショートカットキーは1文字のみ有効です。デフォルトの't'を使用します。");
    }
    trendKeyCode = StringGetCharacter(TrendShortcutKey, 0);
    if(trendKeyCode >= 65 && trendKeyCode <= 90) // A-Z
    {
        trendKeyCode = trendKeyCode + 32; // 小文字に変換
    }
    
    // フィボナッチショートカットキーの初期化
    if(StringLen(FibonacciShortcutKey) != 1)
    {
        FibonacciShortcutKey = "r";
        Print("警告: フィボナッチショートカットキーは1文字のみ有効です。デフォルトの'r'を使用します。");
    }
    fibonacciKeyCode = StringGetCharacter(FibonacciShortcutKey, 0);
    if(fibonacciKeyCode >= 65 && fibonacciKeyCode <= 90) // A-Z
    {
        fibonacciKeyCode = fibonacciKeyCode + 32; // 小文字に変換
    }
    
    // フィボナッチエクスパンションショートカットキーの初期化
    if(StringLen(FibonacciExpansionShortcutKey) != 1)
    {
        FibonacciExpansionShortcutKey = "e";
        Print("警告: フィボナッチエクスパンションショートカットキーは1文字のみ有効です。デフォルトの'e'を使用します。");
    }
    fibonacciExpansionKeyCode = StringGetCharacter(FibonacciExpansionShortcutKey, 0);
    if(fibonacciExpansionKeyCode >= 65 && fibonacciExpansionKeyCode <= 90) // A-Z
    {
        fibonacciExpansionKeyCode = fibonacciExpansionKeyCode + 32; // 小文字に変換
    }
    
    // 同じキーが設定されていないかチェック
    if(horizontalKeyCode == verticalKeyCode || horizontalKeyCode == trendKeyCode || horizontalKeyCode == fibonacciKeyCode || horizontalKeyCode == fibonacciExpansionKeyCode ||
       verticalKeyCode == trendKeyCode || verticalKeyCode == fibonacciKeyCode || verticalKeyCode == fibonacciExpansionKeyCode ||
       trendKeyCode == fibonacciKeyCode || trendKeyCode == fibonacciExpansionKeyCode || fibonacciKeyCode == fibonacciExpansionKeyCode)
    {
        if(horizontalKeyCode == verticalKeyCode)
        {
            VerticalShortcutKey = "v";
            verticalKeyCode = StringGetCharacter(VerticalShortcutKey, 0);
        }
        if(horizontalKeyCode == trendKeyCode || verticalKeyCode == trendKeyCode)
        {
            TrendShortcutKey = "t";
            trendKeyCode = StringGetCharacter(TrendShortcutKey, 0);
        }
        if(horizontalKeyCode == fibonacciKeyCode || verticalKeyCode == fibonacciKeyCode || trendKeyCode == fibonacciKeyCode)
        {
            FibonacciShortcutKey = "r";
            fibonacciKeyCode = StringGetCharacter(FibonacciShortcutKey, 0);
        }
        if(horizontalKeyCode == fibonacciExpansionKeyCode || verticalKeyCode == fibonacciExpansionKeyCode || 
           trendKeyCode == fibonacciExpansionKeyCode || fibonacciKeyCode == fibonacciExpansionKeyCode)
        {
            FibonacciExpansionShortcutKey = "e";
            fibonacciExpansionKeyCode = StringGetCharacter(FibonacciExpansionShortcutKey, 0);
        }
        Print("警告: 重複したショートカットキーが設定されています。デフォルト値に変更しました。");
    }
    
    Print("ショートカットキー設定:");
    Print("  水平線: '" + HorizontalShortcutKey + "' (ASCIIコード: " + IntegerToString(horizontalKeyCode) + ")");
    Print("  垂直線: '" + VerticalShortcutKey + "' (ASCIIコード: " + IntegerToString(verticalKeyCode) + ")");
    Print("  トレンドライン: '" + TrendShortcutKey + "' (ASCIIコード: " + IntegerToString(trendKeyCode) + ")");
    Print("  フィボナッチ: '" + FibonacciShortcutKey + "' (ASCIIコード: " + IntegerToString(fibonacciKeyCode) + ")");
    Print("  フィボナッチエクスパンション: '" + FibonacciExpansionShortcutKey + "' (ASCIIコード: " + IntegerToString(fibonacciExpansionKeyCode) + ")");
}

//+------------------------------------------------------------------+
//| フィボナッチリトレースメントを作成する関数                        |
//+------------------------------------------------------------------+
void CreateFibonacciRetracement(datetime startTime, double startPrice, datetime endTime, double endPrice)
{
    string objectName;
    
    if(AutoNumbering)
    {
        objectName = FibonacciPrefix + " " + IntegerToString(fibonacciCounter);
    }
    else
    {
        objectName = FibonacciPrefix + " " + TimeToString(TimeCurrent(), TIME_SECONDS);
    }
    
    // 同名のオブジェクトが存在する場合は番号を調整
    while(ObjectFind(0, objectName) >= 0)
    {
        if(AutoNumbering)
        {
            fibonacciCounter++;
            objectName = FibonacciPrefix + " " + IntegerToString(fibonacciCounter);
        }
        else
        {
            Sleep(1000); // 1秒待機してタイムスタンプを変更
            objectName = FibonacciPrefix + " " + TimeToString(TimeCurrent(), TIME_SECONDS);
        }
    }
    
    // フィボナッチリトレースメントオブジェクトを作成
    if(ObjectCreate(0, objectName, OBJ_FIBO, 0, startTime, startPrice, endTime, endPrice))
    {
        // フィボナッチリトレースメントのプロパティを設定
        ObjectSetInteger(0, objectName, OBJPROP_COLOR, FibonacciColor);
        ObjectSetInteger(0, objectName, OBJPROP_WIDTH, FibonacciWidth);
        ObjectSetInteger(0, objectName, OBJPROP_STYLE, FibonacciStyle);
        ObjectSetInteger(0, objectName, OBJPROP_BACK, false);
        ObjectSetInteger(0, objectName, OBJPROP_SELECTABLE, true);
        ObjectSetInteger(0, objectName, OBJPROP_SELECTED, false);
        ObjectSetInteger(0, objectName, OBJPROP_HIDDEN, false);
        ObjectSetInteger(0, objectName, OBJPROP_ZORDER, 0);
        ObjectSetInteger(0, objectName, OBJPROP_RAY_RIGHT, false);
        ObjectSetInteger(0, objectName, OBJPROP_RAY_LEFT, false);
        
        // フィボナッチレベルを設定
        SetFibonacciLevels(objectName);
        
        Print("フィボナッチリトレースメントが作成されました: " + objectName);
        Print("始点: " + TimeToString(startTime) + ", 価格: " + DoubleToString(startPrice, _Digits));
        Print("終点: " + TimeToString(endTime) + ", 価格: " + DoubleToString(endPrice, _Digits));
        
        if(AutoNumbering)
        {
            fibonacciCounter++;
        }
        
        // チャートを再描画
        ChartRedraw(0);
    }
    else
    {
        string errorMessage = "フィボナッチリトレースメントの作成に失敗しました: " + objectName;
        Print(errorMessage);
    }
}

//+------------------------------------------------------------------+
//| フィボナッチレベルを設定する関数                                  |
//+------------------------------------------------------------------+
void SetFibonacciLevels(string objectName)
{
    // フィボナッチレベル文字列を配列に分割
    string levels[];
    int count = StringSplit(FibonacciLevels, ',', levels);
    
    // 既存のレベルをクリア
    ObjectSetInteger(0, objectName, OBJPROP_LEVELS, count);
    
    // 各レベルを設定
    for(int i = 0; i < count; i++)
    {
        string levelStr = StringTrimLeft(StringTrimRight(levels[i]));
        double level = StringToDouble(levelStr) / 100.0; // パーセンテージを小数に変換
        
        ObjectSetDouble(0, objectName, OBJPROP_LEVELVALUE, i, level);
        ObjectSetString(0, objectName, OBJPROP_LEVELTEXT, i, levelStr + "%");
        ObjectSetInteger(0, objectName, OBJPROP_LEVELCOLOR, i, FibonacciColor);
        ObjectSetInteger(0, objectName, OBJPROP_LEVELSTYLE, i, FibonacciStyle);
        ObjectSetInteger(0, objectName, OBJPROP_LEVELWIDTH, i, FibonacciWidth);
    }
    
    Print("フィボナッチレベルが設定されました: " + FibonacciLevels);
}

//+------------------------------------------------------------------+
//| フィボナッチプレビューを作成する関数                              |
//+------------------------------------------------------------------+
void CreateFibonacciPreview(datetime startTime, double startPrice, datetime endTime, double endPrice)
{
    // 既存のプレビューがあれば削除
    DeleteFibonacciPreview();
    
    // プレビューフィボナッチを作成
    if(ObjectCreate(0, fibPreviewName, OBJ_FIBO, 0, startTime, startPrice, endTime, endPrice))
    {
        // プレビューフィボナッチのプロパティを設定（半透明）
        ObjectSetInteger(0, fibPreviewName, OBJPROP_COLOR, clrYellow);
        ObjectSetInteger(0, fibPreviewName, OBJPROP_WIDTH, 1);
        ObjectSetInteger(0, fibPreviewName, OBJPROP_STYLE, STYLE_DOT);
        ObjectSetInteger(0, fibPreviewName, OBJPROP_BACK, false);
        ObjectSetInteger(0, fibPreviewName, OBJPROP_SELECTABLE, false);
        ObjectSetInteger(0, fibPreviewName, OBJPROP_SELECTED, false);
        ObjectSetInteger(0, fibPreviewName, OBJPROP_HIDDEN, true);
        ObjectSetInteger(0, fibPreviewName, OBJPROP_ZORDER, 1);
        ObjectSetInteger(0, fibPreviewName, OBJPROP_RAY_RIGHT, false);
        ObjectSetInteger(0, fibPreviewName, OBJPROP_RAY_LEFT, false);
        
        // 簡易フィボナッチレベルを設定（プレビュー用）
        ObjectSetInteger(0, fibPreviewName, OBJPROP_LEVELS, 5);
        ObjectSetDouble(0, fibPreviewName, OBJPROP_LEVELVALUE, 0, 0.0);
        ObjectSetString(0, fibPreviewName, OBJPROP_LEVELTEXT, 0, "0%");
        ObjectSetDouble(0, fibPreviewName, OBJPROP_LEVELVALUE, 1, 0.382);
        ObjectSetString(0, fibPreviewName, OBJPROP_LEVELTEXT, 1, "38.2%");
        ObjectSetDouble(0, fibPreviewName, OBJPROP_LEVELVALUE, 2, 0.5);
        ObjectSetString(0, fibPreviewName, OBJPROP_LEVELTEXT, 2, "50%");
        ObjectSetDouble(0, fibPreviewName, OBJPROP_LEVELVALUE, 3, 0.618);
        ObjectSetString(0, fibPreviewName, OBJPROP_LEVELTEXT, 3, "61.8%");
        ObjectSetDouble(0, fibPreviewName, OBJPROP_LEVELVALUE, 4, 1.0);
        ObjectSetString(0, fibPreviewName, OBJPROP_LEVELTEXT, 4, "100%");
        
        // チャートを再描画
        ChartRedraw(0);
    }
}

//+------------------------------------------------------------------+
//| フィボナッチプレビューを更新する関数                              |
//+------------------------------------------------------------------+
void UpdateFibonacciPreview(datetime startTime, double startPrice, datetime endTime, double endPrice)
{
    if(ObjectFind(0, fibPreviewName) >= 0)
    {
        ObjectMove(0, fibPreviewName, 0, startTime, startPrice);
        ObjectMove(0, fibPreviewName, 1, endTime, endPrice);
        ChartRedraw(0);
    }
    else
    {
        CreateFibonacciPreview(startTime, startPrice, endTime, endPrice);
    }
}

//+------------------------------------------------------------------+
//| フィボナッチプレビューを削除する関数                              |
//+------------------------------------------------------------------+
void DeleteFibonacciPreview()
{
    if(ObjectFind(0, fibPreviewName) >= 0)
    {
        ObjectDelete(0, fibPreviewName);
        ChartRedraw(0);
    }
}

//+------------------------------------------------------------------+
//| フィボナッチエクスパンションを作成する関数                        |
//+------------------------------------------------------------------+
void CreateFibonacciExpansion(datetime time1, double price1, datetime time2, double price2, datetime time3, double price3)
{
    string objectName;
    
    if(AutoNumbering)
    {
        objectName = FibonacciExpansionPrefix + " " + IntegerToString(fibonacciExpansionCounter);
    }
    else
    {
        objectName = FibonacciExpansionPrefix + " " + TimeToString(TimeCurrent(), TIME_SECONDS);
    }
    
    // 同名のオブジェクトが存在する場合は番号を調整
    while(ObjectFind(0, objectName) >= 0)
    {
        if(AutoNumbering)
        {
            fibonacciExpansionCounter++;
            objectName = FibonacciExpansionPrefix + " " + IntegerToString(fibonacciExpansionCounter);
        }
        else
        {
            Sleep(1000); // 1秒待機してタイムスタンプを変更
            objectName = FibonacciExpansionPrefix + " " + TimeToString(TimeCurrent(), TIME_SECONDS);
        }
    }
    
    // フィボナッチエクスパンションオブジェクトを作成
    if(ObjectCreate(0, objectName, OBJ_EXPANSION, 0, time1, price1, time2, price2, time3, price3))
    {
        // フィボナッチエクスパンションのプロパティを設定
        ObjectSetInteger(0, objectName, OBJPROP_COLOR, FibonacciExpansionColor);
        ObjectSetInteger(0, objectName, OBJPROP_WIDTH, FibonacciExpansionWidth);
        ObjectSetInteger(0, objectName, OBJPROP_STYLE, FibonacciExpansionStyle);
        ObjectSetInteger(0, objectName, OBJPROP_BACK, false);
        ObjectSetInteger(0, objectName, OBJPROP_SELECTABLE, true);
        ObjectSetInteger(0, objectName, OBJPROP_SELECTED, false);
        ObjectSetInteger(0, objectName, OBJPROP_HIDDEN, false);
        ObjectSetInteger(0, objectName, OBJPROP_ZORDER, 0);
        ObjectSetInteger(0, objectName, OBJPROP_RAY_RIGHT, false);
        ObjectSetInteger(0, objectName, OBJPROP_RAY_LEFT, false);
        
        // フィボナッチエクスパンションレベルを設定
        SetFibonacciExpansionLevels(objectName);
        
        Print("フィボナッチエクスパンションが作成されました: " + objectName);
        Print("第1点: " + TimeToString(time1) + ", 価格: " + DoubleToString(price1, _Digits));
        Print("第2点: " + TimeToString(time2) + ", 価格: " + DoubleToString(price2, _Digits));
        Print("第3点: " + TimeToString(time3) + ", 価格: " + DoubleToString(price3, _Digits));
        
        if(AutoNumbering)
        {
            fibonacciExpansionCounter++;
        }
        
        // チャートを再描画
        ChartRedraw(0);
    }
    else
    {
        string errorMessage = "フィボナッチエクスパンションの作成に失敗しました: " + objectName;
        Print(errorMessage);
    }
}

//+------------------------------------------------------------------+
//| フィボナッチエクスパンションレベルを設定する関数                  |
//+------------------------------------------------------------------+
void SetFibonacciExpansionLevels(string objectName)
{
    // フィボナッチエクスパンションレベル文字列を配列に分割
    string levels[];
    int count = StringSplit(FibonacciExpansionLevels, ',', levels);
    
    // 既存のレベルをクリア
    ObjectSetInteger(0, objectName, OBJPROP_LEVELS, count);
    
    // 各レベルを設定
    for(int i = 0; i < count; i++)
    {
        string levelStr = StringTrimLeft(StringTrimRight(levels[i]));
        double level = StringToDouble(levelStr) / 100.0; // パーセンテージを小数に変換
        
        ObjectSetDouble(0, objectName, OBJPROP_LEVELVALUE, i, level);
        ObjectSetString(0, objectName, OBJPROP_LEVELTEXT, i, levelStr + "%");
        ObjectSetInteger(0, objectName, OBJPROP_LEVELCOLOR, i, FibonacciExpansionColor);
        ObjectSetInteger(0, objectName, OBJPROP_LEVELSTYLE, i, FibonacciExpansionStyle);
        ObjectSetInteger(0, objectName, OBJPROP_LEVELWIDTH, i, FibonacciExpansionWidth);
    }
    
    Print("フィボナッチエクスパンションレベルが設定されました: " + FibonacciExpansionLevels);
}

//+------------------------------------------------------------------+
//| フィボナッチエクスパンションプレビューを作成する関数              |
//+------------------------------------------------------------------+
void CreateFibonacciExpansionPreview(datetime time1, double price1, datetime time2, double price2, datetime time3, double price3)
{
    // 既存のプレビューがあれば削除
    DeleteFibonacciExpansionPreview();
    
    // プレビューフィボナッチエクスパンションを作成
    if(ObjectCreate(0, fibExpansionPreviewName, OBJ_EXPANSION, 0, time1, price1, time2, price2, time3, price3))
    {
        // プレビューフィボナッチエクスパンションのプロパティを設定（半透明）
        ObjectSetInteger(0, fibExpansionPreviewName, OBJPROP_COLOR, clrCyan);
        ObjectSetInteger(0, fibExpansionPreviewName, OBJPROP_WIDTH, 1);
        ObjectSetInteger(0, fibExpansionPreviewName, OBJPROP_STYLE, STYLE_DOT);
        ObjectSetInteger(0, fibExpansionPreviewName, OBJPROP_BACK, false);
        ObjectSetInteger(0, fibExpansionPreviewName, OBJPROP_SELECTABLE, false);
        ObjectSetInteger(0, fibExpansionPreviewName, OBJPROP_SELECTED, false);
        ObjectSetInteger(0, fibExpansionPreviewName, OBJPROP_HIDDEN, true);
        ObjectSetInteger(0, fibExpansionPreviewName, OBJPROP_ZORDER, 1);
        ObjectSetInteger(0, fibExpansionPreviewName, OBJPROP_RAY_RIGHT, false);
        ObjectSetInteger(0, fibExpansionPreviewName, OBJPROP_RAY_LEFT, false);
        
        // 簡易フィボナッチエクスパンションレベルを設定（プレビュー用）
        ObjectSetInteger(0, fibExpansionPreviewName, OBJPROP_LEVELS, 4);
        ObjectSetDouble(0, fibExpansionPreviewName, OBJPROP_LEVELVALUE, 0, 0.618);
        ObjectSetString(0, fibExpansionPreviewName, OBJPROP_LEVELTEXT, 0, "61.8%");
        ObjectSetDouble(0, fibExpansionPreviewName, OBJPROP_LEVELVALUE, 1, 1.0);
        ObjectSetString(0, fibExpansionPreviewName, OBJPROP_LEVELTEXT, 1, "100%");
        ObjectSetDouble(0, fibExpansionPreviewName, OBJPROP_LEVELVALUE, 2, 1.272);
        ObjectSetString(0, fibExpansionPreviewName, OBJPROP_LEVELTEXT, 2, "127.2%");
        ObjectSetDouble(0, fibExpansionPreviewName, OBJPROP_LEVELVALUE, 3, 1.618);
        ObjectSetString(0, fibExpansionPreviewName, OBJPROP_LEVELTEXT, 3, "161.8%");
        
        // チャートを再描画
        ChartRedraw(0);
    }
}

//+------------------------------------------------------------------+
//| フィボナッチエクスパンションプレビューを更新する関数              |
//+------------------------------------------------------------------+
void UpdateFibonacciExpansionPreview(datetime time1, double price1, datetime time2, double price2, datetime time3, double price3)
{
    if(ObjectFind(0, fibExpansionPreviewName) >= 0)
    {
        ObjectMove(0, fibExpansionPreviewName, 0, time1, price1);
        ObjectMove(0, fibExpansionPreviewName, 1, time2, price2);
        ObjectMove(0, fibExpansionPreviewName, 2, time3, price3);
        ChartRedraw(0);
    }
    else
    {
        CreateFibonacciExpansionPreview(time1, price1, time2, price2, time3, price3);
    }
}

//+------------------------------------------------------------------+
//| フィボナッチエクスパンションプレビューを削除する関数              |
//+------------------------------------------------------------------+
void DeleteFibonacciExpansionPreview()
{
    if(ObjectFind(0, fibExpansionPreviewName) >= 0)
    {
        ObjectDelete(0, fibExpansionPreviewName);
        ChartRedraw(0);
    }
}