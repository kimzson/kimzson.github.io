# 決策樹：用身體測量值分類三種企鵝
# 課程：機器學習，決策樹
# 執行方式：把工作目錄設在本檔所在資料夾，再整份執行

library(palmerpenguins)
library(rpart)
library(rpart.plot)
library(caret)
dir.create("images", showWarnings = FALSE)

## 1. 資料整理：只留五個欄位都完整的個案 ---------------------------------
vars <- c("species", "bill_length_mm", "bill_depth_mm",
          "flipper_length_mm", "body_mass_g")
dat <- as.data.frame(penguins[, vars])
dat <- dat[complete.cases(dat), ]
dat$species <- droplevels(factor(dat$species))
cat("完整個案數：", nrow(dat), "\n")

## 2. 依品種分層，切成 70% 訓練、30% 測試 ---------------------------------
set.seed(42)
idx   <- as.integer(createDataPartition(dat$species, p = 0.7, list = FALSE))
train <- dat[idx, ]
test  <- dat[-idx, ]
print(rbind(train = table(train$species), test = table(test$species)))

## 3. 三棵樹：較大樹、預剪枝樹、1-SE 後剪枝樹 -----------------------------
set.seed(2026)
tree_big <- rpart(species ~ ., data = train, method = "class",
                  control = rpart.control(cp = 0, minsplit = 2, minbucket = 1,
                                          maxdepth = 30, xval = 10))
tree_pre <- rpart(species ~ ., data = train, method = "class",
                  control = rpart.control(maxdepth = 3, minsplit = 10,
                                          minbucket = 3, cp = 0.01, xval = 0))
cp_tab <- tree_big$cptable
i_min  <- which.min(cp_tab[, "xerror"])
limit  <- cp_tab[i_min, "xerror"] + cp_tab[i_min, "xstd"]
cp_1se <- cp_tab[which(cp_tab[, "xerror"] <= limit)[1], "CP"]
tree_post <- prune(tree_big, cp = cp_1se)

## 4. 比較 ----------------------------------------------------------------
acc    <- function(m, d) mean(predict(m, d, type = "class") == d$species)
leaves <- function(m) sum(m$frame$var == "<leaf>")
models <- list("較大樹" = tree_big, "預剪枝樹" = tree_pre, "1-SE 後剪枝樹" = tree_post)
comparison <- data.frame(
  model     = names(models),
  leaves    = sapply(models, leaves),
  train_acc = round(100 * sapply(models, acc, d = train), 2),
  test_acc  = round(100 * sapply(models, acc, d = test), 2),
  row.names = NULL)
print(comparison)
write.csv(comparison, "model_comparison.csv", row.names = FALSE, fileEncoding = "UTF-8")

## 5. 預剪枝樹：測試集混淆矩陣（列＝預測，欄＝實際） ------------------------
cm <- confusionMatrix(predict(tree_pre, test, type = "class"), test$species)
print(cm$table)
print(round(cm$byClass[, "Sensitivity"], 4))

## 6. 新個案的路徑與預測 --------------------------------------------------
new_penguin <- data.frame(bill_length_mm = 46, bill_depth_mm = 18,
                          flipper_length_mm = 190, body_mass_g = 3500)
print(tree_pre)
print(predict(tree_pre, new_penguin, type = "class"))
print(round(predict(tree_pre, new_penguin, type = "prob"), 2))

## 7. 圖 ------------------------------------------------------------------
png("images/tree.png", 1200, 800, res = 150)
rpart.plot(tree_pre, type = 4, extra = 104, digits = 4, box.palette = "BuGn",
           main = "Pre-pruned decision tree")
dev.off()

m  <- as.data.frame(cm$table)
g1 <- ggplot(m, aes(Reference, Prediction, fill = Freq)) +
  geom_tile(color = "white") + geom_text(aes(label = Freq), size = 7) +
  scale_fill_gradient(low = "#F2F6F8", high = "#5FA8A0", guide = "none") +
  labs(title = "Confusion matrix (test set, n = 101)", x = "Actual", y = "Predicted") +
  theme_minimal(base_size = 14)
ggsave("images/confusion_matrix.png", g1, width = 6, height = 4.5, dpi = 150, bg = "white")

imp <- tree_pre$variable.importance
imp <- data.frame(feature = names(imp), pct = 100 * imp / sum(imp))
print(imp, row.names = FALSE)
g2 <- ggplot(imp, aes(reorder(feature, pct), pct)) +
  geom_col(width = 0.55, fill = "#2F7F79") +
  geom_text(aes(label = sprintf("%.1f%%", pct)), hjust = -0.15) + coord_flip() +
  scale_y_continuous(limits = c(0, 35)) +
  labs(title = "Variable importance (pre-pruned tree)", x = NULL, y = "%") +
  theme_minimal(base_size = 13)
ggsave("images/importance.png", g2, width = 6.5, height = 3.5, dpi = 150, bg = "white")
