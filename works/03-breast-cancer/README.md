# 乳癌良性與惡性分類：LDA、QDA、SVM

完整報告：[HW01_report.pdf](report/HW01_report.pdf)｜程式：[01_analysis_LDA_QDA_SVM.R](01_analysis_LDA_QDA_SVM.R)（課程提供的分析程式）

## 資料與流程
Wisconsin 乳癌資料 569 筆（良性 357、惡性 212），30 項細胞核特徵。先分層切出 80% 訓練、20% 測試，再**只用訓練資料**估計標準化與 PCA，取前 5 個主成分建模。

## 結果（測試集 115 筆，陽性＝惡性）

| 模型 | Accuracy | Sensitivity | Specificity | 漏判惡性 |
|---|---|---|---|---|
| LDA | 98.3% | 95.3% | 100.0% | 2 |
| QDA | 98.3% | 97.7% | 98.6% | 1 |
| Linear SVM | 98.3% | 97.7% | 98.6% | 1 |
| RBF-SVM | 98.3% | 95.3% | 100.0% | 2 |

![模型比較](results/metric_comparison.png)
![PCA 投影](results/pca_plot.png)

## 重點
四個模型的 Accuracy 一樣，但漏判惡性的數量不同。篩檢時漏判的代價最大，所以要看 Sensitivity。不過 1 筆和 2 筆差距很小，而且只切分一次，不能說 QDA 一定比較好，也不能直接用於臨床診斷。

資料來源：[UCI Breast Cancer Wisconsin (Diagnostic)](https://archive.ics.uci.edu/dataset/17/breast-cancer-wisconsin-diagnostic)
