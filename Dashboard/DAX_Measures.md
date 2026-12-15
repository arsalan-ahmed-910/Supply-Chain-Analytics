# DAX Measures

All measures used in the Power BI report **Supply Chain Intelligence: End-to-End Performance**.

- **Power BI file:** `Supply-Chain-Performance-Analytics.pbix`
- **Fact table:** `dataco_cleaned`
- **Date table:** `Calendar`

---

## 1. Sales and Profit

### Total Revenue
Total sales value of all order items.
```
Total Revenue = SUM ( dataco_cleaned[sales] )
```

### Total Profit
Total profit of all order items.
```
Total Profit = SUM ( dataco_cleaned[profit] )
```

### Profit Margin %
How much profit is made on every dollar of revenue.
```
Profit Margin % = DIVIDE ( [Total Profit], [Total Revenue], 0 )
```

### Total Orders
Number of unique orders. One order can have many items.
```
Total Orders = DISTINCTCOUNT ( dataco_cleaned[order_id] )
```

### Total Order Items
Number of rows (order items) in the data.
```
Total Order Items = COUNTROWS ( dataco_cleaned )
```

### Average Order Value
Average revenue per order.
```
Average Order Value = DIVIDE ( [Total Revenue], [Total Orders], 0 )
```

### Avg Monthly Sales
Average sales per month in the selected period.
```
Avg Monthly Sales =
AVERAGEX ( VALUES ( 'Calendar'[Month Label] ), [Total Revenue] )
```

### Avg Monthly Profit
Average profit per month in the selected period.
```
Avg Monthly Profit =
AVERAGEX ( VALUES ( 'Calendar'[Month Label] ), [Total Profit] )
```

---

## 2. Delivery Performance

### Late Delivery Rate %
Share of unique orders that were delivered late. This is the main KPI of the dashboard (target: under 10%).
```
Late Delivery Rate % =
DIVIDE (
    CALCULATE (
        DISTINCTCOUNT ( dataco_cleaned[order_id] ),
        dataco_cleaned[delivery_status] = "Late delivery"
    ),
    DISTINCTCOUNT ( dataco_cleaned[order_id] )
)
```

### Late Delivery Orders
Number of unique orders delivered late.
```
Late Delivery Orders =
CALCULATE (
    DISTINCTCOUNT ( dataco_cleaned[order_id] ),
    dataco_cleaned[delivery_status] = "Late delivery"
)
```

### Average Shipping Days
Average number of days between the order date and the shipping date.
```
Average Shipping Days =
AVERAGEX (
    dataco_cleaned,
    DATEDIFF (
        dataco_cleaned[order_date],
        dataco_cleaned[shipping_date],
        DAY
    )
)
```

---

## 3. Business Risk

### Revenue at Risk
Revenue that comes from late orders.
```
Revenue at Risk =
CALCULATE (
    SUM ( dataco_cleaned[sales] ),
    dataco_cleaned[delivery_status] = "Late delivery"
)
```

### Revenue at Risk %
Share of total revenue that comes from late orders.
```
Revenue at Risk % =
DIVIDE ( [Revenue at Risk], SUM ( dataco_cleaned[sales] ) )
```

### Profit at Risk
Profit that comes from late orders.
```
Profit at Risk =
CALCULATE (
    SUM ( dataco_cleaned[profit] ),
    dataco_cleaned[delivery_status] = "Late delivery"
)
```

### Loss Making Items
Number of order items with negative profit.
```
Loss Making Items =
CALCULATE (
    COUNTROWS ( dataco_cleaned ),
    dataco_cleaned[profit] < 0
)
```

### Loss Making Item Rate %
Share of order items that lose money.
```
Loss Making Item Rate % =
DIVIDE ( [Loss Making Items], [Total Order Items], 0 )
```

---

## 4. Labels and Risk Indicators

### Date Range Label
Shows the selected date range as text on the dashboard.
```
Date Range Label =
FORMAT ( MIN ( 'Calendar'[Date] ), "MMM dd, yyyy" )
    & " – "
    & FORMAT ( MAX ( 'Calendar'[Date] ), "MMM dd, yyyy" )
```

### Risk Dot
Shows a dot in the risk matrix when there is data.
```
Risk Dot =
IF ( ISBLANK ( [Late Delivery Rate %] ), BLANK (), "●" )
```

### Risk Colour
Colour of the risk dot: red at 60% late or more, yellow at 45% or more, green below that.
```
Risk Colour =
IF (
    ISBLANK ( [Late Delivery Rate %] ),
    BLANK (),
    SWITCH (
        TRUE (),
        [Late Delivery Rate %] >= 0.60, "🔴",
        [Late Delivery Rate %] >= 0.45, "🟡",
        "🟢"
    )
)
```

---

## 5. Custom SVG Visuals

These measures return SVG images (data category: **Image URL**), which are used to build the custom gauge and bars instead of the default Power BI visuals.

### Bar SVG
A coloured bar showing the late rate for each row of a table.
```
Bar SVG =
VAR _v = [Late Delivery Rate %]
VAR _w = ROUND ( _v * 200, 0 )
VAR _c =
    SWITCH (
        TRUE (),
        _v >= 0.5, "rgb(255,98,51)",
        _v >= 0.4, "rgb(255,177,53)",
        _v >= 0.2, "rgb(165,116,251)",
        "rgb(78,216,128)"
    )
RETURN
IF (
    ISBLANK ( _v ),
    BLANK (),
    "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 330 30' width='330' height='30'>"
        & "<rect x='0' y='3' width='" & _w & "' height='24' rx='12' fill='" & _c & "'/>"
        & "<text x='" & ( _w + 10 ) & "' y='22' font-family='Segoe UI,Arial' font-size='18' font-weight='700' fill='rgb(255,255,255)'>"
        & FORMAT ( _v, "0.0%" ) & "</text></svg>"
)
```

### Late Rate Gauge SVG
A custom gauge showing the overall late rate against the 10% target.
```
Late Rate Gauge SVG =
VAR _target = 0.10
VAR _rate = COALESCE ( [Late Delivery Rate %], 0 )
VAR _pct    = FORMAT ( _rate * 100, "0.0", "en-US" ) & "%25"
VAR _tgtPct = FORMAT ( _target * 100, "0", "en-US" ) & "%25"
VAR _n      = 14
VAR _sweep  = 270 * _rate
VAR _step   = _sweep / _n
VAR _aEnd   = ( 135 + _sweep ) * PI () / 180
VAR _xEnd   = FORMAT ( 150 + 90 * COS ( _aEnd ), "0.0", "en-US" )
VAR _yEnd   = FORMAT ( 130 + 90 * SIN ( _aEnd ), "0.0", "en-US" )
VAR _large  = IF ( _sweep > 180, 1, 0 )

-- Target geometry
VAR _aS     = 135 * PI () / 180
VAR _aT     = ( 135 + 270 * _target ) * PI () / 180
VAR _gx1    = FORMAT ( 150 + 106 * COS ( _aS ), "0.0", "en-US" )
VAR _gy1    = FORMAT ( 130 + 106 * SIN ( _aS ), "0.0", "en-US" )
VAR _gx2    = FORMAT ( 150 + 106 * COS ( _aT ), "0.0", "en-US" )
VAR _gy2    = FORMAT ( 130 + 106 * SIN ( _aT ), "0.0", "en-US" )
VAR _tx1    = FORMAT ( 150 + 78 * COS ( _aT ), "0.0", "en-US" )
VAR _ty1    = FORMAT ( 130 + 78 * SIN ( _aT ), "0.0", "en-US" )
VAR _tx2    = FORMAT ( 150 + 112 * COS ( _aT ), "0.0", "en-US" )
VAR _ty2    = FORMAT ( 130 + 112 * SIN ( _aT ), "0.0", "en-US" )
VAR _lx     = FORMAT ( 150 + 128 * COS ( _aT ), "0.0", "en-US" )
VAR _ly     = FORMAT ( 134 + 128 * SIN ( _aT ), "0.0", "en-US" )

VAR _glow =
    IF (
        _rate <= 0,
        "",
        "<path d='M86.4 193.6 A90 90 0 " & _large & " 1 " & _xEnd & " " & _yEnd &
        "' fill='none' stroke='rgb(255,154,46)' stroke-opacity='0.14' stroke-width='36' stroke-linecap='round'/>"
    )

VAR _segments =
    IF (
        _rate <= 0,
        "",
        CONCATENATEX (
            GENERATESERIES ( 0, _n - 1, 1 ),
            VAR _k  = [Value]
            VAR _a1 = ( 135 + _k * _step ) * PI () / 180
            VAR _a2 = ( 135 + ( _k + 1 ) * _step ) * PI () / 180
            VAR _t  = _k / ( _n - 1 )
            RETURN
                "<path d='M" & FORMAT ( 150 + 90 * COS ( _a1 ), "0.0", "en-US" ) & " " &
                               FORMAT ( 130 + 90 * SIN ( _a1 ), "0.0", "en-US" ) &
                " A90 90 0 0 1 " & FORMAT ( 150 + 90 * COS ( _a2 ), "0.0", "en-US" ) & " " &
                                   FORMAT ( 130 + 90 * SIN ( _a2 ), "0.0", "en-US" ) &
                "' fill='none' stroke='rgb(255," & FORMAT ( 77 + 141 * _t, "0", "en-US" ) & "," &
                FORMAT ( 58 + 11 * _t, "0", "en-US" ) &
                ")' stroke-width='20' stroke-linecap='round'/>",
            "",
            [Value], ASC
        )
    )

VAR _panel =
    "<rect width='300' height='260' rx='24' fill='rgb(11,26,74)'/>"

-- Green safe-zone arc (0% to target) on the outer edge
VAR _safe =
    "<path d='M" & _gx1 & " " & _gy1 & " A106 106 0 0 1 " & _gx2 & " " & _gy2 &
    "' fill='none' stroke='rgb(34,197,94)' stroke-width='6' stroke-linecap='round'/>"

-- Thick white target tick with dark outline so it shows over the orange
VAR _tick =
    "<line x1='" & _tx1 & "' y1='" & _ty1 & "' x2='" & _tx2 & "' y2='" & _ty2 &
    "' stroke='rgb(11,26,74)' stroke-width='9' stroke-linecap='round'/>" &
    "<line x1='" & _tx1 & "' y1='" & _ty1 & "' x2='" & _tx2 & "' y2='" & _ty2 &
    "' stroke='white' stroke-width='5' stroke-linecap='round'/>"

VAR _tickLabel =
    "<text x='" & _lx & "' y='" & _ly & "' text-anchor='middle' font-family='Arial' font-size='16' font-weight='bold' fill='rgb(34,197,94)'>" & _tgtPct & "</text>"

VAR _svg =
    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 300 260' width='300' height='260'>" &
    _panel &
    "<path d='M86.4 193.6 A90 90 0 1 1 213.6 193.6' fill='none' stroke='rgb(29,58,143)' stroke-opacity='0.55' stroke-width='20' stroke-linecap='round'/>" &
    _glow &
    _segments &
    _safe &
    _tick &
    _tickLabel &
    "<g fill='none' stroke='rgb(56,189,248)' stroke-width='2.4' stroke-linecap='round' stroke-linejoin='round'>" &
        "<rect x='130' y='78' width='22' height='18' rx='2'/>" &
        "<path d='M152 83 H161 L168 90 V96 H152'/>" &
        "<path d='M156 87 H160 L163 90 H156 Z'/>" &
        "<circle cx='139' cy='99' r='3.5' fill='rgb(11,26,74)'/>" &
        "<circle cx='160' cy='99' r='3.5' fill='rgb(11,26,74)'/>" &
    "</g>" &
    "<text x='150' y='150' text-anchor='middle' font-family='Arial' font-size='36' font-weight='bold' fill='white'>" & _pct & "</text>" &
    "<text x='150' y='176' text-anchor='middle' font-family='Arial' font-size='15' fill='rgb(229,231,235)'>Overall</text>" &
    "<text x='150' y='196' text-anchor='middle' font-family='Arial' font-size='15' fill='rgb(229,231,235)'>Late Rate</text>" &
    "<text x='150' y='236' text-anchor='middle' font-family='Arial' font-size='15' font-weight='bold' fill='rgb(56,189,248)'>Target: under " & _tgtPct & "</text>" &
    "</svg>"
RETURN
    "data:image/svg+xml;utf8," & _svg
```

### Market Late Rate SVG
A bar panel comparing the late rate of all five markets.
```
Market Late Rate SVG =
VAR _L = DIVIDE ( CALCULATE ( DISTINCTCOUNT ( dataco_cleaned[order_id] ), dataco_cleaned[delivery_status] = "Late delivery", dataco_cleaned[market] = "LATAM" ), CALCULATE ( DISTINCTCOUNT ( dataco_cleaned[order_id] ), dataco_cleaned[market] = "LATAM" ), 0 )
VAR _E = DIVIDE ( CALCULATE ( DISTINCTCOUNT ( dataco_cleaned[order_id] ), dataco_cleaned[delivery_status] = "Late delivery", dataco_cleaned[market] = "Europe" ), CALCULATE ( DISTINCTCOUNT ( dataco_cleaned[order_id] ), dataco_cleaned[market] = "Europe" ), 0 )
VAR _P = DIVIDE ( CALCULATE ( DISTINCTCOUNT ( dataco_cleaned[order_id] ), dataco_cleaned[delivery_status] = "Late delivery", dataco_cleaned[market] = "Pacific Asia" ), CALCULATE ( DISTINCTCOUNT ( dataco_cleaned[order_id] ), dataco_cleaned[market] = "Pacific Asia" ), 0 )
VAR _U = DIVIDE ( CALCULATE ( DISTINCTCOUNT ( dataco_cleaned[order_id] ), dataco_cleaned[delivery_status] = "Late delivery", dataco_cleaned[market] = "USCA" ), CALCULATE ( DISTINCTCOUNT ( dataco_cleaned[order_id] ), dataco_cleaned[market] = "USCA" ), 0 )
VAR _A = DIVIDE ( CALCULATE ( DISTINCTCOUNT ( dataco_cleaned[order_id] ), dataco_cleaned[delivery_status] = "Late delivery", dataco_cleaned[market] = "Africa" ), CALCULATE ( DISTINCTCOUNT ( dataco_cleaned[order_id] ), dataco_cleaned[market] = "Africa" ), 0 )
VAR _O = DIVIDE ( CALCULATE ( DISTINCTCOUNT ( dataco_cleaned[order_id] ), dataco_cleaned[delivery_status] = "Late delivery" ), DISTINCTCOUNT ( dataco_cleaned[order_id] ), 0 )

VAR _Max = MAX ( MAX ( _L, _E ), MAX ( _P, MAX ( _U, _A ) ) )
VAR _Scale = DIVIDE ( 80, _Max, 0 )
VAR _wL = MAX ( 8, ROUND ( _L * _Scale, 0 ) )
VAR _wE = MAX ( 8, ROUND ( _E * _Scale, 0 ) )
VAR _wP = MAX ( 8, ROUND ( _P * _Scale, 0 ) )
VAR _wU = MAX ( 8, ROUND ( _U * _Scale, 0 ) )
VAR _wA = MAX ( 8, ROUND ( _A * _Scale, 0 ) )

VAR _W = "fill='rgb(255,255,255)'"
VAR _F = "font-family='Segoe UI,Arial' font-size='15' font-weight='600' "
VAR _FB = "font-family='Segoe UI,Arial' font-size='17' font-weight='700' "

RETURN
"data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 250 236' preserveAspectRatio='xMidYMid meet' width='250' height='236'>"
& "<rect width='250' height='236' rx='14' fill='rgb(20,40,94)'/>"
& "<text x='10' y='24' font-family='Segoe UI,Arial' font-size='20' font-weight='700' " & _W & ">Market Performance</text>"
& "<text x='10' y='44' font-family='Segoe UI,Arial' font-size='13' font-weight='600' fill='rgb(203,213,225)'>% orders late | Overall " & FORMAT ( _O, "0.0%" ) & "</text>"

& "<text x='10' y='81' " & _F & _W & ">LATAM</text>"
& "<rect x='98' y='62' width='" & _wL & "' height='26' rx='13' fill='rgb(255,98,51)'/>"
& "<text x='" & ( 104 + _wL ) & "' y='81' " & _FB & _W & ">" & FORMAT ( _L, "0.0%" ) & "</text>"

& "<text x='10' y='115' " & _F & _W & ">Europe</text>"
& "<rect x='98' y='96' width='" & _wE & "' height='26' rx='13' fill='rgb(255,177,53)'/>"
& "<text x='" & ( 104 + _wE ) & "' y='115' " & _FB & _W & ">" & FORMAT ( _E, "0.0%" ) & "</text>"

& "<text x='10' y='149' " & _F & _W & ">Pacific Asia</text>"
& "<rect x='98' y='130' width='" & _wP & "' height='26' rx='13' fill='rgb(165,116,251)'/>"
& "<text x='" & ( 104 + _wP ) & "' y='149' " & _FB & _W & ">" & FORMAT ( _P, "0.0%" ) & "</text>"

& "<text x='10' y='183' " & _F & _W & ">USCA</text>"
& "<rect x='98' y='164' width='" & _wU & "' height='26' rx='13' fill='rgb(43,176,255)'/>"
& "<text x='" & ( 104 + _wU ) & "' y='183' " & _FB & _W & ">" & FORMAT ( _U, "0.0%" ) & "</text>"

& "<text x='10' y='217' " & _F & _W & ">Africa</text>"
& "<rect x='98' y='198' width='" & _wA & "' height='26' rx='13' fill='rgb(78,216,128)'/>"
& "<text x='" & ( 104 + _wA ) & "' y='217' " & _FB & _W & ">" & FORMAT ( _A, "0.0%" ) & "</text>"
& "</svg>"
```
