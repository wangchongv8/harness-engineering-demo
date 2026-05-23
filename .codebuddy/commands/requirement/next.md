# /requirement:next

门禁自检通过后，推进到下一阶段。

## 用法

```
/requirement:next
```

## 行为

1. 检查当前阶段门禁是否全部通过
2. 若通过 → 更新 `state.json` 推进阶段
3. 若未通过 → 输出阻塞项列表，拒绝推进
