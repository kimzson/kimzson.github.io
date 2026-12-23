# 探索分析與降維：PCA、t-SNE、UMAP

課堂筆記本，已全部執行並保留結果。

| 筆記本 | 內容 |
|---|---|
| [00_EDA](00_EDA_intro_penguins.ipynb) | 企鵝資料的探索分析 |
| [01_PCA](01_PCA_intro_penguins_detailed.ipynb) | 把 4 個測量值壓成 2 維 |
| [02_tSNE](02_tSNE_breast_cancer.ipynb) | 乳癌資料，看 t-SNE 的限制 |
| [03_UMAP](03_UMAP_and_comparison_digits.ipynb) | 手寫數字，三種方法比較 |

## 主要結果
**PCA**：前兩個主成分合計保留 88.2% 的變異（PC1 68.8%、PC2 19.3%）。Gentoo 明顯分開，Adelie 和 Chinstrap 有部分重疊。

![PCA](images/01_04.png)

**三種方法比較**：同樣是 1,797 張手寫數字，PCA 的顏色混在一起，t-SNE 和 UMAP 能把多數數字分成一群一群。

![比較](images/03_03.png)

**t-SNE 要小心解讀**：同一份資料換 perplexity，圖就不一樣，所以群的大小和群之間的距離不能直接解讀。

![perplexity](images/02_03.png)
