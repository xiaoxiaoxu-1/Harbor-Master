# 用户对话心情记录表设计文档

## 表结构概述

设计了一套完整的数据库表结构，用于存储用户的重要对话记录并追踪心情变化，包含4个主要表：

### 1. user_conversation_moods (用户对话心情记录表)
**核心表，存储每次重要对话的详细信息**

#### 字段说明：
- `id`: 主键，UUID格式
- `user_id`: 用户ID，关联auth.users表
- `conversation_id`: 对话标识符，用于关联具体对话
- `conversation_content`: 对话内容，TEXT格式存储完整对话
- `mood_before`: 对话前心情状态
- `mood_after`: 对话后心情状态
- `mood_score`: 心情评分（1-10分），量化心情状态
- `mood_change`: 心情变化值（可计算得出）
- `conversation_type`: 对话类型（ai_chat, human_chat, system_dialogue等）
- `is_important`: 标记是否为重要对话
- `emotional_keywords`: 情感关键词数组，用于情感分析
- `context_summary`: 对话上下文摘要

### 2. user_mood_trends (用户心情趋势表)
**统计用户每日心情变化趋势**

#### 字段说明：
- `user_id`: 用户ID
- `date`: 日期
- `average_mood_score`: 当日平均心情评分
- `conversation_count`: 当日对话数量
- `positive_moments`: 积极时刻数量
- `negative_moments`: 消极时刻数量
- `mood_volatility`: 心情波动指数，反映情绪稳定性

### 3. emotion_tags (情感标签表)
**标准化的情感标签库**

#### 字段说明：
- `tag_name`: 标签名称（如：快乐、焦虑、兴奋等）
- `tag_category`: 标签分类（positive, negative, neutral）
- `color_code`: 前端显示的颜色代码
- `description`: 标签描述

### 4. conversation_emotion_tags (对话情感关联表)
**关联对话记录和情感标签**

#### 字段说明：
- `conversation_id`: 关联的对话记录ID
- `emotion_tag_id`: 情感标签ID
- `confidence_score`: 情感识别的置信度（0-1）

## 设计优势

### 1. 数据完整性
- 使用UUID主键确保全局唯一性
- 外键约束保证数据关联完整性
- 检查约束确保数据有效性（如心情评分范围）

### 2. 查询性能优化
- 创建了关键索引：用户ID、创建时间、心情评分、对话类型等
- 支持高效的用户心情历史查询和趋势分析

### 3. 安全性
- 启用行级安全策略（RLS）
- 用户只能访问自己的数据
- 支持精细的权限控制

### 4. 扩展性
- 模块化设计，便于后续功能扩展
- 情感标签独立管理，便于机器学习优化
- 支持多种对话类型

## 使用建议

### 1. 数据采集策略

#### 心情评分标准：
- 1-2分：严重负面情绪（抑郁、极度焦虑）
- 3-4分：负面情绪（沮丧、担忧、紧张）
- 5-6分：中性情绪（平静、一般）
- 7-8分：正面情绪（愉快、满意）
- 9-10分：强烈正面情绪（兴奋、狂喜）

#### 对话类型分类：
- `ai_chat`: 与AI助手的对话
- `human_chat`: 与真人的对话
- `system_dialogue`: 系统交互对话
- `self_reflection`: 自我反思对话
- `counseling`: 咨询对话

### 2. 数据分析应用

#### 心情趋势分析：
```sql
-- 查询用户最近7天的心情变化趋势
SELECT 
  date,
  average_mood_score,
  conversation_count,
  mood_volatility
FROM user_mood_trends 
WHERE user_id = $1 
  AND date >= CURRENT_DATE - INTERVAL '7 days'
ORDER BY date DESC;
```

#### 情感模式识别：
```sql
-- 分析用户常见情感模式
SELECT 
  et.tag_name,
  et.tag_category,
  COUNT(*) as occurrence_count,
  AVG(cet.confidence_score) as avg_confidence
FROM conversation_emotion_tags cet
JOIN emotion_tags et ON cet.emotion_tag_id = et.id
JOIN user_conversation_moods ucm ON cet.conversation_id = ucm.id
WHERE ucm.user_id = $1
GROUP BY et.id, et.tag_name, et.tag_category
ORDER BY occurrence_count DESC;
```

### 3. 前端展示建议

#### 心情日历视图：
- 按日期显示心情评分的颜色深浅
- 标记重要的积极/消极时刻
- 支持点击查看详细对话内容

#### 情感分析图表：
- 心情趋势折线图
- 情感分布饼图
- 心情波动性分析
- 对话类型与心情关联分析

#### 智能提醒功能：
- 检测到连续低分心情时发送关怀提醒
- 识别心情异常波动时的预警机制
- 推荐个性化的心理健康建议

### 4. 数据隐私保护

#### 敏感数据处理：
- 对话内容加密存储
- 定期清理过期数据
- 提供数据导出和删除功能

#### 匿名化分析：
- 脱敏处理进行群体分析
- 聚合统计数据保护个人隐私
- 符合GDPR等隐私法规要求

## 技术实现建议

### 1. 实时心情分析
```javascript
// 保存对话记录并分析心情变化
async function saveConversationMood(conversationData) {
  const { data, error } = await supabase
    .from('user_conversation_moods')
    .insert({
      user_id: conversationData.userId,
      conversation_id: conversationData.conversationId,
      conversation_content: conversationData.content,
      mood_before: conversationData.moodBefore,
      mood_after: conversationData.moodAfter,
      mood_score: conversationData.moodScore,
      conversation_type: conversationData.type,
      emotional_keywords: conversationData.keywords,
      context_summary: conversationData.summary
    });
  
  // 更新当日心情趋势
  await updateMoodTrend(conversationData.userId);
  
  return data;
}
```

### 2. 批量数据分析
```sql
-- 创建每日心情趋势汇总函数
CREATE OR REPLACE FUNCTION update_daily_mood_trends()
RETURNS void AS $$
BEGIN
  INSERT INTO user_mood_trends (user_id, date, average_mood_score, conversation_count, positive_moments, negative_moments)
  SELECT 
    user_id,
    DATE(created_at) as date,
    AVG(mood_score) as average_mood_score,
    COUNT(*) as conversation_count,
    COUNT(*) FILTER (WHERE mood_score >= 7) as positive_moments,
    COUNT(*) FILTER (WHERE mood_score <= 4) as negative_moments
  FROM user_conversation_moods
  WHERE DATE(created_at) = CURRENT_DATE - INTERVAL '1 day'
  GROUP BY user_id, DATE(created_at)
  ON CONFLICT (user_id, date) 
  DO UPDATE SET
    average_mood_score = EXCLUDED.average_mood_score,
    conversation_count = EXCLUDED.conversation_count,
    positive_moments = EXCLUDED.positive_moments,
    negative_moments = EXCLUDED.negative_moments,
    mood_volatility = STDDEV(mood_score) OVER (PARTITION BY user_id);
END;
$$ LANGUAGE plpgsql;
```

## 后续扩展方向

### 1. AI情感分析集成
- 集成自然语言处理API
- 自动识别情感关键词
- 智能生成心情评分

### 2. 心理健康评估
- 生成心理健康报告
- 提供个性化建议
- 对比同龄人群数据

### 3. 社交功能
- 匿名心情分享
- 心情支持社区
- 专业咨询师对接

### 4. 预警系统
- 自杀倾向检测
- 心理危机干预
- 紧急联系人通知

这个设计为用户提供了一个完整的对话心情记录和分析系统，既能保护隐私，又能提供有价值的心理健康洞察。