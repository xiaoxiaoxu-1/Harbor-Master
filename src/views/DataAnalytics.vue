<template>
  <Layout>
    <!-- 页面头部 -->
    <div class="mb-6">
      <div class="flex items-center justify-between">
        <div>
          <h2 class="text-2xl font-bold text-text-primary">数据分析</h2>
          <nav class="flex items-center space-x-2 text-sm text-text-secondary mt-1">
            <span>首页</span>
            <i class="fas fa-chevron-right text-xs"></i>
            <span>数据分析</span>
          </nav>
        </div>
        <div class="flex items-center space-x-3">
          <button class="px-4 py-2 bg-white border border-gray-300 rounded-lg text-sm font-medium text-text-secondary hover:bg-gray-50">
            <i class="fas fa-download mr-2"></i>导出数据
          </button>
        </div>
      </div>
    </div>

    <!-- 时间筛选 -->
    <div class="bg-white rounded-xl shadow-card p-6 mb-6">
      <div class="flex items-center space-x-4">
        <span class="text-sm font-medium text-gray-700">时间范围：</span>
        <select class="border border-gray-300 rounded-lg px-3 py-2 text-sm">
          <option value="7">近7天</option>
          <option value="30">近30天</option>
          <option value="90">近90天</option>
          <option value="365">近1年</option>
        </select>
        <span class="text-sm text-gray-500">2024-01-01 至 2024-01-31</span>
      </div>
    </div>

    <!-- 核心指标卡片 -->
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
      <div class="metric-card card-hover rounded-xl p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm font-medium text-text-secondary">用户活跃度</p>
            <p class="text-2xl font-bold text-text-primary mt-2">78.5%</p>
            <p class="text-sm text-success mt-1">
              <i class="fas fa-arrow-up mr-1"></i>+5.2%
            </p>
          </div>
          <div class="w-12 h-12 bg-primary bg-opacity-10 rounded-lg flex items-center justify-center">
            <i class="fas fa-chart-line text-primary text-xl"></i>
          </div>
        </div>
      </div>

      <div class="metric-card card-hover rounded-xl p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm font-medium text-text-secondary">内容发布量</p>
            <p class="text-2xl font-bold text-text-primary mt-2">1,245</p>
            <p class="text-sm text-success mt-1">
              <i class="fas fa-arrow-up mr-1"></i>+12.3%
            </p>
          </div>
          <div class="w-12 h-12 bg-secondary bg-opacity-10 rounded-lg flex items-center justify-center">
            <i class="fas fa-edit text-secondary text-xl"></i>
          </div>
        </div>
      </div>

      <div class="metric-card card-hover rounded-xl p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm font-medium text-text-secondary">用户留存率</p>
            <p class="text-2xl font-bold text-text-primary mt-2">65.8%</p>
            <p class="text-sm text-warning mt-1">
              <i class="fas fa-minus mr-1"></i>-2.1%
            </p>
          </div>
          <div class="w-12 h-12 bg-warning bg-opacity-10 rounded-lg flex items-center justify-center">
            <i class="fas fa-users text-warning text-xl"></i>
          </div>
        </div>
      </div>

      <div class="metric-card card-hover rounded-xl p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm font-medium text-text-secondary">互动率</p>
            <p class="text-2xl font-bold text-text-primary mt-2">42.3%</p>
            <p class="text-sm text-info mt-1">
              <i class="fas fa-arrow-up mr-1"></i>+8.7%
            </p>
          </div>
          <div class="w-12 h-12 bg-tertiary bg-opacity-10 rounded-lg flex items-center justify-center">
            <i class="fas fa-comments text-tertiary text-xl"></i>
          </div>
        </div>
      </div>
    </div>

    <!-- 图表区域 -->
    <div class="grid grid-cols-1 lg:grid-cols-2 gap-6 mb-8">
      <div class="bg-white rounded-xl shadow-card p-6">
        <h3 class="text-lg font-semibold text-text-primary mb-4">用户活跃趋势</h3>
        <div class="chart-container">
          <canvas ref="userActivityChart"></canvas>
        </div>
      </div>

      <div class="bg-white rounded-xl shadow-card p-6">
        <h3 class="text-lg font-semibold text-text-primary mb-4">内容类型分布</h3>
        <div class="chart-container">
          <canvas ref="contentTypeChart"></canvas>
        </div>
      </div>

      <div class="bg-white rounded-xl shadow-card p-6">
        <h3 class="text-lg font-semibold text-text-primary mb-4">用户情绪分析</h3>
        <div class="chart-container">
          <canvas ref="emotionAnalysisChart"></canvas>
        </div>
      </div>

      <div class="bg-white rounded-xl shadow-card p-6">
        <h3 class="text-lg font-semibold text-text-primary mb-4">热门话题趋势</h3>
        <div class="chart-container">
          <canvas ref="topicTrendChart"></canvas>
        </div>
      </div>
    </div>

    <!-- 数据表格 -->
    <div class="bg-white rounded-xl shadow-card p-6">
      <h3 class="text-lg font-semibold text-text-primary mb-4">详细数据统计</h3>
      <div class="overflow-x-auto">
        <table class="w-full text-sm">
          <thead>
            <tr class="bg-gray-50">
              <th class="px-4 py-2 text-left">日期</th>
              <th class="px-4 py-2 text-left">新增用户</th>
              <th class="px-4 py-2 text-left">活跃用户</th>
              <th class="px-4 py-2 text-left">发帖数</th>
              <th class="px-4 py-2 text-left">评论数</th>
              <th class="px-4 py-2 text-left">点赞数</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="item in tableData" :key="item.date" class="border-b">
              <td class="px-4 py-2">{{ item.date }}</td>
              <td class="px-4 py-2">{{ item.newUsers }}</td>
              <td class="px-4 py-2">{{ item.activeUsers }}</td>
              <td class="px-4 py-2">{{ item.posts }}</td>
              <td class="px-4 py-2">{{ item.comments }}</td>
              <td class="px-4 py-2">{{ item.likes }}</td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>
  </Layout>
</template>

<script>
import { ref, onMounted } from 'vue'
import { Chart } from 'chart.js/auto'
import Layout from '../components/Layout.vue'

export default {
  name: 'DataAnalytics',
  components: {
    Layout
  },
  setup() {
    const userActivityChart = ref(null)
    const contentTypeChart = ref(null)
    const emotionAnalysisChart = ref(null)
    const topicTrendChart = ref(null)

    // 模拟表格数据
    const tableData = [
      { date: '2024-01-01', newUsers: 15, activeUsers: 245, posts: 89, comments: 234, likes: 567 },
      { date: '2024-01-02', newUsers: 18, activeUsers: 267, posts: 92, comments: 245, likes: 589 },
      { date: '2024-01-03', newUsers: 22, activeUsers: 289, posts: 105, comments: 267, likes: 623 },
      { date: '2024-01-04', newUsers: 19, activeUsers: 302, posts: 98, comments: 278, likes: 645 }
    ]

    const initCharts = () => {
      // 用户活跃趋势图
      if (userActivityChart.value) {
        new Chart(userActivityChart.value, {
          type: 'line',
          data: {
            labels: ['1月', '2月', '3月', '4月', '5月', '6月'],
            datasets: [{
              label: '日活跃用户',
              data: [245, 289, 312, 345, 378, 402],
              borderColor: '#6366f1',
              backgroundColor: 'rgba(99, 102, 241, 0.1)',
              tension: 0.4
            }]
          }
        })
      }

      // 内容类型分布图
      if (contentTypeChart.value) {
        new Chart(contentTypeChart.value, {
          type: 'pie',
          data: {
            labels: ['情感分享', '生活记录', '问题求助', '知识分享', '其他'],
            datasets: [{
              data: [35, 25, 20, 15, 5],
              backgroundColor: ['#6366f1', '#8b5cf6', '#06b6d4', '#10b981', '#f59e0b']
            }]
          }
        })
      }

      // 情绪分析图
      if (emotionAnalysisChart.value) {
        new Chart(emotionAnalysisChart.value, {
          type: 'bar',
          data: {
            labels: ['开心', '平静', '难过', '焦虑', '兴奋'],
            datasets: [{
              label: '情绪分布',
              data: [35, 28, 15, 12, 10],
              backgroundColor: '#6366f1'
            }]
          }
        })
      }

      // 热门话题趋势图
      if (topicTrendChart.value) {
        new Chart(topicTrendChart.value, {
          type: 'line',
          data: {
            labels: ['第1周', '第2周', '第3周', '第4周'],
            datasets: [
              {
                label: '情感话题',
                data: [45, 52, 48, 55],
                borderColor: '#6366f1'
              },
              {
                label: '生活记录',
                data: [38, 42, 45, 49],
                borderColor: '#8b5cf6'
              },
              {
                label: '职场分享',
                data: [25, 28, 32, 35],
                borderColor: '#06b6d4'
              }
            ]
          }
        })
      }
    }

    onMounted(() => {
      initCharts()
    })

    return {
      userActivityChart,
      contentTypeChart,
      emotionAnalysisChart,
      topicTrendChart,
      tableData
    }
  }
}
</script>

<style scoped>
/* 样式已通过全局CSS定义 */
</style>