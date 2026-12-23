# 隨機森林與集群分析：企鵝資料
# 課程：機器學習，隨機森林與集群分析
# 執行方式：把工作目錄設在本檔所在資料夾，再整份執行

library(palmerpenguins)
library(rpart)
library(randomForest)
library(cluster)
library(caret)
dir.create("images", showWarnings = FALSE)

features <- c("bill_length_mm", "bill_depth_mm", "flipper_length_mm", "body_mass_g")
dat <- as.data.frame(penguins[, c("species", features)])
dat <- dat[complete.cases(dat), ]
dat$species <- droplevels(factor(dat$species))

## A. 隨機森林 vs. 單一決策樹（同一份 101 筆測試資料） ----------------------
set.seed(42)
idx   <- as.integer(caret::createDataPartition(dat$species, p = 0.7, list = FALSE))
train <- dat[idx, ]
test  <- dat[-idx, ]
tree_pre <- rpart(species ~ ., data = train, method = "class",
                  control = rpart.control(maxdepth = 3, minsplit = 10,
                                          minbucket = 3, cp = 0.01, xval = 0))
set.seed(2026)
rf <- randomForest(species ~ ., data = train, ntree = 500, mtry = 2, importance = TRUE)
pred_tree <- predict(tree_pre, test, type = "class")
pred_rf   <- predict(rf, test)
print(table(Predicted = pred_rf, Actual = test$species))
cat("決策樹正確：", sum(pred_tree == test$species), "/", nrow(test), "\n")
cat("隨機森林正確：", sum(pred_rf == test$species), "/", nrow(test), "\n")
cat("OOB 誤差：", round(100 * tail(rf$err.rate[, "OOB"], 1), 2), "%\n")

## B. 分群：不使用 species ------------------------------------------------
X <- dat[, features]
Z <- scale(X)                       # 標準化，避免體重（公克）主導距離
d <- dist(Z)

ks   <- 2:6
fits <- lapply(ks, function(k) { set.seed(2026); kmeans(Z, k, nstart = 50, iter.max = 100) })
k_summary <- data.frame(
  K = ks,
  WSS = round(sapply(fits, function(m) m$tot.withinss), 2),
  Silhouette = round(sapply(fits, function(m) mean(silhouette(m$cluster, d)[, 3])), 3))
print(k_summary)
write.csv(k_summary, "k_summary.csv", row.names = FALSE)

km3 <- fits[[which(ks == 3)]]
profile <- cbind(n = as.vector(table(km3$cluster)),
                 round(aggregate(X, list(cluster = km3$cluster), mean), 1))
print(profile)
write.csv(profile, "cluster_profile.csv", row.names = FALSE)
print(table(Cluster = km3$cluster, Species = dat$species))   # 分完群才拿品種對照

## C. 階層式分群，以及「不標準化」會怎樣 ------------------------------------
hc3 <- cutree(hclust(d, method = "ward.D2"), k = 3)
print(table(Kmeans = km3$cluster, Hierarchical = hc3))
set.seed(2026)
km_raw <- kmeans(X, 3, nstart = 50, iter.max = 100)
cat("標準化分群的平均輪廓係數：", round(mean(silhouette(km3$cluster, d)[, 3]), 3), "\n")
cat("原尺度分群的平均輪廓係數：", round(mean(silhouette(km_raw$cluster, d)[, 3]), 3), "\n")

## D. 圖 ------------------------------------------------------------------
cols <- c("#0072B2", "#D55E00", "#009E73")
png("images/clusters.png", 1050, 750, res = 150)
par(mar = c(4.5, 4.5, 3, 1))
plot(X$bill_length_mm, X$flipper_length_mm, col = cols[km3$cluster],
     pch = c(19, 17, 15)[km3$cluster],
     xlab = "Bill length (mm)", ylab = "Flipper length (mm)",
     main = "K-means, K = 3 (4 standardized features)")
legend("topleft", paste("Cluster", 1:3), col = cols, pch = c(19, 17, 15), bty = "n")
dev.off()

png("images/choose_k.png", 1200, 540, res = 150)
par(mfrow = c(1, 2), mar = c(4.5, 4.5, 2.5, 1))
plot(ks, k_summary$WSS, type = "b", pch = 19, xlab = "K", ylab = "Within-cluster SS", main = "WSS")
plot(ks, k_summary$Silhouette, type = "b", pch = 19, xlab = "K", ylab = "Mean silhouette", main = "Silhouette")
dev.off()

png("images/rf_oob.png", 900, 620, res = 150)
par(mar = c(4.5, 4.5, 2.5, 1))
plot(rf$err.rate[, "OOB"], type = "l", lwd = 2, col = "#2F7F79",
     xlab = "Number of trees", ylab = "OOB error", main = "Random forest: OOB error")
dev.off()
