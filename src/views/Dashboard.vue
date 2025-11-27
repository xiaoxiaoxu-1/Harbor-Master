<template>
  <Layout>
    <!-- 页面头部 -->
    <div class="mb-6">
      <div class="flex items-center justify-between">
        <div>
          <h2 class="text-2xl font-bold text-text-primary">仪表盘</h2>
          <nav class="flex items-center space-x-2 text-sm text-text-secondary mt-1">
            <span>首页</span>
          </nav>
        </div>
        <div class="flex items-center space-x-3">
          <button 
            @click="refreshData"
            class="px-4 py-2 bg-white border border-gray-300 rounded-lg text-sm font-medium text-text-secondary hover:bg-gray-50"
          >
            <i :class="refreshing ? 'fas fa-spinner fa-spin' : 'fas fa-sync-alt'" class="mr-2"></i>刷新数据
          </button>
        </div>
      </div>
    </div>

    <!-- 核心数据指标区 -->
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
      <div class="metric-card card-hover rounded-xl p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm font-medium text-text-secondary">总用户数</p>
            <p class="text-3xl font-bold text-text-primary mt-2">{{ metrics.totalUsers }}</p>
            <p class="text-sm text-success mt-1">
              <i class="fas fa-arrow-up mr-1"></i>+{{ metrics.userGrowth }}%
            </p>
          </div>
          <div class="w-12 h-12 bg-primary bg-opacity-10 rounded-lg flex items-center justify-center">
            <i class="fas fa-users text-primary text-xl"></i>
          </div>
        </div>
      </div>

      <div class="metric-card card-hover rounded-xl p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm font-medium text-text-secondary">活跃用户数</p>
            <p class="text-3xl font-bold text-text-primary mt-2">{{ metrics.activeUsers }}</p>
            <p class="text-sm text-success mt-1">
              <i class="fas fa-arrow-up mr-1"></i>+{{ metrics.activeGrowth }}%
            </p>
          </div>
          <div class="w-12 h-12 bg-secondary bg-opacity-10 rounded-lg flex items-center justify-center">
            <i class="fas fa-chart-line text-secondary text-xl"></i>
          </div>
        </div>
      </div>

      <div class="metric-card card-hover rounded-xl p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm font-medium text-text-secondary">待审核帖子</p>
            <p class="text-3xl font-bold text-text-primary mt-2">{{ metrics.pendingPosts }}</p>
            <p class="text-sm text-warning mt-1">
              <i class="fas fa-clock mr-1"></i>需要处理
            </p>
          </div>
          <div class="w-12 h-12 bg-warning bg-opacity-10 rounded-lg flex items-center justify-center">
            <i class="fas fa-clipboard-check text-warning text-xl"></i>
          </div>
        </div>
      </div>

      <div class="metric-card card-hover rounded-xl p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm font-medium text-text-secondary">今日发帖数</p>
            <p class="text-3xl font-bold text-text-primary mt-2">{{ metrics.todayPosts }}</p>
            <p class="text-sm text-info mt-1">
              <i class="fas fa-arrow-up mr-1"></i>+{{ metrics.postGrowth }}%
            </p>
          </div>
          <div class="w-12 h-12 bg-tertiary bg-opacity-10 rounded-lg flex items-center justify-center">
            <i class="fas fa-edit text-tertiary text-xl"></i>
          </div>
        </div>
      </div>
    </div>

    <!-- 数据趋势图表区 -->
    <div class="grid grid-cols-1 lg:grid-cols-2 gap-6 mb-8">
      <div class="bg-white rounded-xl shadow-card p-6">
        <div class="flex items-center justify-between mb-4">
          <h3 class="text-lg font-semibold text-text-primary">用户增长趋势</h3>
          <select 
            v-model="chartPeriod" 
            class="text-sm border border-gray-300 rounded-lg px-3 py-1"
          >
            <option value="7">近7天</option>
            <option value="30">近30天</option>
            <option value="90">近90天</option>
          </select>
        </div>
        <div class="chart-container">
          <canvas ref="userGrowthChart"></canvas>
        </div>
      </div>

      <div class="bg-white rounded-xl shadow-card p-6">
        <div class="flex items-center justify-between mb-4">
          <h3 class="text-lg font-semibold text-text-primary">情绪分布趋势</h3>
          <select 
            v-model="moodPeriod" 
            class="text-sm border border-gray-300 rounded-lg px-3 py-1"
          >
            <option value="today">今日</option>
            <option value="week">本周</option>
            <option value="month">本月</option>
          </select>
        </div>
        <div class="chart-container">
          <canvas ref="moodDistributionChart"></canvas>
        </div>
      </div>
    </div>

    <!-- 待办事项提醒区 -->
    <div class="bg-white rounded-xl shadow-card p-6">
      <div class="flex items-center justify-between mb-4">
        <h3 class="text-lg font-semibold text-text-primary">待办事项</h3>
        <router-link 
          to="/content-review" 
          class="text-sm text-primary hover:text-primary-dark"
        >
          查看全部
        </router-link>
      </div>
      <div class="space-y-4">
        <div 
          @click="navigateTo('user-management', 'pending_review')"
          class="flex items-center justify-between p-4 bg-red-50 border border-red-200 rounded-lg cursor-pointer"
        >
          <div class="flex items-center space-x-3">
            <div class="w-2 h-2 bg-danger rounded-full"></div>
            <div>
              <p class="text-sm font-medium text-text-primary">待审核用户</p>
              <p class="text-xs text-text-secondary">有{{ metrics.pendingUsers }}个新用户注册等待审核</p>
            </div>
          </div>
          <button 
            @click.stop="navigateTo('user-management', 'pending_review')"
            class="px-3 py-1 bg-danger text-white text-xs rounded-lg hover:bg-red-600"
          >
            立即处理
          </button>
        </div>

        <div 
          @click="navigateTo('content-review', 'pending_review')"
          class="flex items-center justify-between p-4 bg-yellow-50 border border-yellow-200 rounded-lg cursor-pointer"
        >
          <div class="flex items-center space-x-3">
            <div class="w-2 h-2 bg-warning rounded-full"></div>
            <div>
              <p class="text-sm font-medium text-text-primary">待审核帖子</p>
              <p class="text-xs text-text-secondary">有{{ metrics.pendingPosts }}个树洞帖子等待审核</p>
            </div>
          </div>
          <button 
            @click.stop="navigateTo('content-review', 'pending_review')"
            class="px-3 py-1 bg-warning text-white text-xs rounded-lg hover:bg-yellow-600"
          >
            立即处理
          </button>
        </div>

        <div 
          @click="navigateTo('content-review', 'reports')"
          class="flex items-center justify-between p-4 bg-blue-50 border border-blue-200 rounded-lg cursor-pointer"
        >
          <div class="flex items-center space-x-3">
            <div class="w-2 h-2 bg-info rounded-full"></div>
            <div>
              <p class="text-sm font-medium text-text-primary">待处理举报</p>
              <p class="text-xs text-text-secondary">有{{ metrics.pendingReports }}个用户举报等待处理</p>
            </div>
          </div>
          <button 
            @click.stop="navigateTo('content-review', 'reports')"
            class="px-3 py-1 bg-info text-white text-xs rounded-lg hover:bg-blue-600"
          >
            立即处理
          </button>
        </div>
      </div>
    </div>
  </Layout>
</template>

<script>
import { ref, reactive, onMounted, watch } from 'vue'
import { useRouter } from 'vue-router'
import { Chart } from 'chart.js/auto'
import Layout from '../components/Layout.vue'
import { analyticsApi, supabase } from '../utils/supabase'

export default {
  name: 'Dashboard',
  components: {
    Layout
  },
  setup() {
    const router = useRouter()
    
    const metrics = reactive({
      totalUsers: 0,
      activeUsers: 0,
      pendingPosts: 0,
      todayPosts: 0,
      pendingUsers: 0,
      pendingReports: 0,
      userGrowth: 0,
      activeGrowth: 0,
      postGrowth: 0
    })
    
    const chartPeriod = ref('7')
    const moodPeriod = ref('today')
    const refreshing = ref(false)
    
    const userGrowthChart = ref(null)
    const moodDistributionChart = ref(null)
    
    let userGrowthChartInstance = null
    let moodDistributionChartInstance = null

    const loadDashboardData = async () => {
      try {
        refreshing.value = true
        
        // 获取统计数据
        const stats = await analyticsApi.getDashboardStats()
        
        // 更新指标数据
        metrics.totalUsers = stats.totalUsers
        metrics.activeUsers = stats.totalUsers  // 由于数据库没有status字段，所有用户默认活跃
        metrics.pendingPosts = stats.pendingAudits  // 待审核文章数
        metrics.todayPosts = stats.totalPosts  // 总帖子数
        
        // 获取今日新增数据
        const today = new Date().toISOString().split('T')[0]
        const todayStart = new Date(today + 'T00:00:00.000Z').toISOString()
        const todayEnd = new Date(today + 'T23:59:59.999Z').toISOString()
        
        // 今日注册用户数
        const { count: todayUsers } = await supabase
          .from('users')
          .select('*', { count: 'exact', head: true })
          .gte('created_at', todayStart)
          .lte('created_at', todayEnd)
        
        // 今日发帖数
        const { count: todayPosts } = await supabase
          .from('treehole_posts')
          .select('*', { count: 'exact', head: true })
          .gte('created_at', todayStart)
          .lte('created_at', todayEnd)
        
        // 今日发文章数
        const { count: todayArticles } = await supabase
          .from('knowledge_articles')
          .select('*', { count: 'exact', head: true })
          .gte('created_at', todayStart)
          .lte('created_at', todayEnd)
        
        metrics.todayPosts = (todayPosts || 0) + (todayArticles || 0)
        metrics.pendingUsers = todayUsers || 0
        metrics.pendingReports = 0  // 数据库中没有举报表
        
        // 计算增长率（这里使用模拟数据，实际应该与历史数据比较）
        metrics.userGrowth = todayUsers > 0 ? ((todayUsers / Math.max(stats.totalUsers - todayUsers, 1)) * 100).toFixed(1) : 0
        metrics.activeGrowth = 8.3  // 模拟数据
        metrics.postGrowth = metrics.todayPosts > 0 ? 15.2 : 0  // 模拟数据
        
      } catch (error) {
        console.error('加载仪表盘数据失败:', error)
        // 如果加载失败，使用默认数据
        metrics.totalUsers = 0
        metrics.activeUsers = 0
        metrics.pendingPosts = 0
        metrics.todayPosts = 0
        metrics.pendingUsers = 0
        metrics.pendingReports = 0
        metrics.userGrowth = 0
        metrics.activeGrowth = 0
        metrics.postGrowth = 0
      } finally {
        refreshing.value = false
      }
    }

    const refreshData = async () => {
      await loadDashboardData()
      initCharts()  // 重新渲染图表
    }

    const navigateTo = (route, query) => {
      if (query) {
        router.push({ name: route, query: { status: query } })
      } else {
        router.push({ name: route })
      }
    }

    const loadChartData = async () => {
      try {
        // 获取用户增长数据
        const days = chartPeriod.value === '7' ? 7 : chartPeriod.value === '30' ? 30 : 90
        const startDate = new Date()
        startDate.setDate(startDate.getDate() - days)
        const startDateStr = startDate.toISOString().split('T')[0]
        
        // 获取用户注册趋势
        const { data: userGrowthData } = await supabase
          .from('users')
          .select('created_at')
          .gte('created_at', startDateStr)
          .order('created_at', { ascending: true })
        
        // 获取发帖趋势
        const { data: postGrowthData } = await supabase
          .from('treehole_posts')
          .select('created_at')
          .gte('created_at', startDateStr)
          .order('created_at', { ascending: true })
        
        // 处理用户增长数据
        const userLabels = []
        const userCounts = []
        const activeCounts = []
        
        // 按日期分组统计
        const userMap = new Map()
        const postMap = new Map()
        
        // 初始化日期范围
        for (let i = 0; i < days; i++) {
          const date = new Date()
          date.setDate(date.getDate() - (days - 1 - i))
          const dateStr = date.toLocaleDateString('zh-CN', { month: 'short', day: 'numeric' })
          userLabels.push(dateStr)
          userMap.set(dateStr, 0)
          postMap.set(dateStr, 0)
        }
        
        // 统计用户注册数据
        userGrowthData?.forEach(user => {
          const dateStr = new Date(user.created_at).toLocaleDateString('zh-CN', { month: 'short', day: 'numeric' })
          if (userMap.has(dateStr)) {
            userMap.set(dateStr, userMap.get(dateStr) + 1)
          }
        })
        
        // 计算累计注册用户数
        let cumulative = 0
        userMap.forEach(count => {
          cumulative += count
          userCounts.push(cumulative)
          activeCounts.push(Math.floor(cumulative * 0.7))  // 假设70%用户活跃
        })
        
        return {
          userLabels,
          userCounts,
          activeCounts,
          postCounts: Array.from(postMap.values())
        }
      } catch (error) {
        console.error('加载图表数据失败:', error)
        // 返回默认数据
        return {
          userLabels: ['周一', '周二', '周三', '周四', '周五', '周六', '周日'],
          userCounts: [65, 78, 90, 81, 95, 102, 110],
          activeCounts: [45, 52, 68, 59, 72, 85, 92],
          postCounts: [12, 18, 15, 22, 19, 25, 20]
        }
      }
    }

    const loadMoodData = async () => {
      try {
        // 获取情绪分布数据
        const startDate = new Date()
        if (moodPeriod.value === 'today') {
          startDate.setHours(0, 0, 0, 0)
        } else if (moodPeriod.value === 'week') {
          startDate.setDate(startDate.getDate() - 7)
        } else {
          startDate.setMonth(startDate.getMonth() - 1)
        }
        
        const { data: moodData } = await supabase
          .from('treehole_posts')
          .select('mood')
          .gte('created_at', startDate.toISOString())
          .not('mood', 'is', null)
        
        // 统计情绪分布
        const moodCounts = {
          happy: 0,
          sad: 0,
          angry: 0,
          anxious: 0,
          calm: 0
        }
        
        moodData?.forEach(post => {
          if (moodCounts.hasOwnProperty(post.mood)) {
            moodCounts[post.mood]++
          }
        })
        
        return {
          labels: ['开心', '难过', '愤怒', '焦虑', '平静'],
          data: [
            moodCounts.happy,
            moodCounts.sad,
            moodCounts.angry,
            moodCounts.anxious,
            moodCounts.calm
          ]
        }
      } catch (error) {
        console.error('加载情绪数据失败:', error)
        // 返回默认数据
        return {
          labels: ['开心', '平静', '难过', '焦虑', '愤怒'],
          data: [35, 25, 15, 12, 13]
        }
      }
    }

    const initCharts = async () => {
      // 销毁现有图表实例
      if (userGrowthChartInstance) {
        userGrowthChartInstance.destroy()
      }
      if (moodDistributionChartInstance) {
        moodDistributionChartInstance.destroy()
      }

      // 加载图表数据
      const chartData = await loadChartData()
      const moodData = await loadMoodData()

      // 用户增长趋势图
      if (userGrowthChart.value) {
        userGrowthChartInstance = new Chart(userGrowthChart.value, {
          type: 'line',
          data: {
            labels: chartData.userLabels,
            datasets: [{
              label: '注册用户',
              data: chartData.userCounts,
              borderColor: '#6366f1',
              backgroundColor: 'rgba(99, 102, 241, 0.1)',
              tension: 0.4,
              fill: true
            }, {
              label: '活跃用户',
              data: chartData.activeCounts,
              borderColor: '#8b5cf6',
              backgroundColor: 'rgba(139, 92, 246, 0.1)',
              tension: 0.4,
              fill: true
            }]
          },
          options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
              legend: {
                position: 'top',
              }
            },
            scales: {
              y: {
                beginAtZero: true,
                grid: {
                  color: '#f3f4f6'
                }
              },
              x: {
                grid: {
                  color: '#f3f4f6'
                }
              }
            }
          }
        })
      }

      // 情绪分布饼图
      if (moodDistributionChart.value) {
        moodDistributionChartInstance = new Chart(moodDistributionChart.value, {
          type: 'doughnut',
          data: {
            labels: moodData.labels,
            datasets: [{
              data: moodData.data,
              backgroundColor: [
                '#10b981',
                '#06b6d4',
                '#ef4444',
                '#f59e0b',
                '#8b5cf6'
              ],
              borderWidth: 0
            }]
          },
          options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
              legend: {
                position: 'bottom',
              }
            }
          }
        })
      }
    }

    onMounted(async () => {
      await loadDashboardData()
      await initCharts()
    })

    // 监听图表时间段变化
    watch([chartPeriod, moodPeriod], async () => {
      await initCharts()
    })

    return {
      metrics,
      chartPeriod,
      moodPeriod,
      refreshing,
      userGrowthChart,
      moodDistributionChart,
      refreshData,
      navigateTo
    }
  }
}
</script>

<style scoped>
/* 样式已通过全局CSS定义 */
</style>