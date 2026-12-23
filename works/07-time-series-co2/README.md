# SARIMA 對上 LSTM：預測 CO₂ 濃度

課程：機器學習第十五週｜筆記本：[week15_time_series.ipynb](week15_time_series.ipynb)

資料是 Mauna Loa 每月大氣 CO₂ 濃度，最後 60 個月當測試期。

| 模型 | RMSE (ppm) | MASE |
|---|---|---|
| **SARIMA(1,1,1)(0,1,1)12** | **0.945** | 0.678 |
| SARIMA 與 LSTM 平均 | 1.313 | － |
| LSTM | 1.731 | 1.244 |
| Drift | 3.208 | 2.154 |
| 季節天真 | 5.727 | 4.119 |

![預測圖](images/fig_07.png)

## 發現
- 這份資料趨勢穩定、季節固定、筆數不多，SARIMA 比 LSTM 適合。
- 一步預測時兩者很接近：SARIMA 0.307、LSTM 0.354。
- 結論只對這個測試期成立，換測試期可能改變。
