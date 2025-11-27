<template>
  <Layout>
    <!-- 页面头部 -->
    <div class="page-header">
      <div class="flex items-center justify-between">
        <div>
          <h2 class="text-2xl font-bold text-text-primary">资料库管理</h2>
          <nav class="flex items-center space-x-2 text-sm text-text-secondary mt-1">
            <span>资料库</span>
            <i class="fas fa-chevron-right text-xs"></i>
            <span>资料库管理</span>
          </nav>
        </div>
        <div class="flex items-center space-x-3">
          <button 
            @click="showUploadModal = true"
            class="px-4 py-2 bg-primary text-white rounded-lg text-sm font-medium hover:bg-primary/90 transition-colors"
          >
            <i class="fas fa-plus mr-2"></i>上传资料
          </button>
          <button @click="refreshData" class="px-4 py-2 bg-white border border-gray-300 rounded-lg text-sm font-medium text-text-secondary hover:bg-gray-50">
            <i class="fas fa-sync-alt mr-2"></i>刷新数据
          </button>
        </div>
      </div>
    </div>

    <!-- 统计信息卡片 -->
    <div class="grid grid-cols-1 md:grid-cols-3 lg:grid-cols-4 gap-6 mb-6">
      <div class="metric-card card-hover rounded-xl p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm font-medium text-text-secondary">总文章数</p>
            <p class="text-3xl font-bold text-text-primary mt-2">{{ totalArticles }}</p>
            <p class="text-sm text-success mt-1">
              <i class="fas fa-arrow-up mr-1"></i>+5.2%
            </p>
          </div>
          <div class="w-12 h-12 bg-primary bg-opacity-10 rounded-lg flex items-center justify-center">
            <i class="fas fa-file-alt text-primary text-xl"></i>
          </div>
        </div>
      </div>

      <div class="metric-card card-hover rounded-xl p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm font-medium text-text-secondary">总观看量</p>
            <p class="text-3xl font-bold text-text-primary mt-2">{{ formatNumber(totalViews) }}</p>
            <p class="text-sm text-success mt-1">
              <i class="fas fa-arrow-up mr-1"></i>+18.7%
            </p>
          </div>
          <div class="w-12 h-12 bg-secondary bg-opacity-10 rounded-lg flex items-center justify-center">
            <i class="fas fa-eye text-secondary text-xl"></i>
          </div>
        </div>
      </div>

      <div class="metric-card card-hover rounded-xl p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm font-medium text-text-secondary">平均观看量</p>
            <p class="text-3xl font-bold text-text-primary mt-2">{{ averageViews }}</p>
            <p class="text-sm text-success mt-1">
              <i class="fas fa-arrow-up mr-1"></i>+12.3%
            </p>
          </div>
          <div class="w-12 h-12 bg-tertiary bg-opacity-10 rounded-lg flex items-center justify-center">
            <i class="fas fa-chart-bar text-tertiary text-xl"></i>
          </div>
        </div>
      </div>

      <div class="metric-card card-hover rounded-xl p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm font-medium text-text-secondary">通过率</p>
            <p class="text-3xl font-bold text-text-primary mt-2">{{ approvalRate }}%</p>
            <p class="text-sm text-success mt-1">
              <i class="fas fa-arrow-up mr-1"></i>+3.1%
            </p>
          </div>
          <div class="w-12 h-12 bg-success bg-opacity-10 rounded-lg flex items-center justify-center">
            <i class="fas fa-check-circle text-success text-xl"></i>
          </div>
        </div>
      </div>
    </div>

    <!-- 搜索和筛选 -->
    <div class="bg-white rounded-xl p-4 mb-6">
      <div class="flex flex-col md:flex-row md:items-center md:justify-between gap-4">
        <div class="flex items-center space-x-4">
          <div class="relative">
            <input 
              v-model="searchQuery"
              type="text" 
              placeholder="搜索资料标题..."
              class="w-64 pl-10 pr-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent"
            >
            <i class="fas fa-search absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400"></i>
          </div>
          
          <select v-model="statusFilter" class="border border-gray-300 rounded-lg px-4 py-2 focus:outline-none focus:ring-2 focus:ring-primary">
            <option value="">全部状态</option>
            <option value="published">已发布</option>
            <option value="draft">草稿</option>
            <option value="pending">待审核</option>
            <option value="rejected">已拒绝</option>
          </select>
          
          <select v-model="categoryFilter" class="border border-gray-300 rounded-lg px-4 py-2 focus:outline-none focus:ring-2 focus:ring-primary">
            <option value="">全部分类</option>
            <option value="technology">技术文章</option>
            <option value="news">新闻资讯</option>
            <option value="tutorial">教程指南</option>
            <option value="research">研究报告</option>
          </select>
        </div>
        
        <div class="flex items-center space-x-2">
          <span class="text-sm text-text-secondary">排序:</span>
          <select v-model="sortBy" class="border border-gray-300 rounded-lg px-4 py-2 focus:outline-none focus:ring-2 focus:ring-primary">
            <option value="views">观看量</option>
            <option value="date">发布时间</option>
            <option value="title">标题</option>
          </select>
          
          <button 
            @click="sortOrder = sortOrder === 'asc' ? 'desc' : 'asc'"
            class="p-2 rounded-lg hover:bg-gray-100"
          >
            <i :class="sortOrder === 'asc' ? 'fas fa-sort-amount-up' : 'fas fa-sort-amount-down'"></i>
          </button>
        </div>
      </div>
    </div>

    <!-- 文章列表 -->
    <div class="bg-white rounded-xl overflow-hidden">
      <div class="overflow-x-auto">
        <table class="w-full">
          <thead class="bg-gray-50">
            <tr>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">资料标题</th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">分类</th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">状态</th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">观看量</th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">发布时间</th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">操作</th>
            </tr>
          </thead>
          <tbody class="bg-white divide-y divide-gray-200">
            <tr v-for="article in filteredArticles" :key="article.id" class="hover:bg-gray-50">
              <td class="px-6 py-4 whitespace-nowrap">
                <div class="flex items-center">
                  <div class="flex-shrink-0 h-10 w-10 bg-primary bg-opacity-10 rounded-lg flex items-center justify-center">
                    <i class="fas fa-file-alt text-primary"></i>
                  </div>
                  <div class="ml-4">
                    <div class="text-sm font-medium text-gray-900">{{ article.title }}</div>
                    <div class="text-sm text-gray-500">{{ article.author }}</div>
                  </div>
                </div>
              </td>
              <td class="px-6 py-4 whitespace-nowrap">
                <span :class="getCategoryClass(article.category)" class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full">
                  {{ getCategoryLabel(article.category) }}
                </span>
              </td>
              <td class="px-6 py-4 whitespace-nowrap">
                <span :class="getStatusClass(article.status)" class="px-2 inline-flex text-xs leading-5 font-semibold rounded-full">
                  {{ getStatusLabel(article.status) }}
                </span>
              </td>
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                <div class="flex items-center">
                  <i class="fas fa-eye text-gray-400 mr-1"></i>
                  {{ formatNumber(article.views) }}
                </div>
              </td>
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                {{ formatDate(article.publishDate) }}
              </td>
              <td class="px-6 py-4 whitespace-nowrap text-sm font-medium">
                <div class="flex items-center space-x-2">
                  <button @click="viewArticle(article)" class="text-primary hover:text-primary/80">
                    <i class="fas fa-eye"></i>
                  </button>
                  <button @click="editArticle(article)" class="text-info hover:text-info/80">
                    <i class="fas fa-edit"></i>
                  </button>
                  <button @click="deleteArticle(article)" class="text-danger hover:text-danger/80">
                    <i class="fas fa-trash"></i>
                  </button>
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
      
      <!-- 分页 -->
      <div class="bg-white px-6 py-4 border-t border-gray-200">
        <div class="flex items-center justify-between">
          <div class="text-sm text-gray-700">
            显示第 1 到 {{ Math.min(filteredArticles.length, 10) }} 条，共 {{ filteredArticles.length }} 条记录
          </div>
          <div class="flex items-center space-x-2">
            <button class="px-3 py-1 border border-gray-300 rounded text-sm hover:bg-gray-50">
              上一页
            </button>
            <button class="px-3 py-1 border border-gray-300 rounded text-sm bg-primary text-white">
              1
            </button>
            <button class="px-3 py-1 border border-gray-300 rounded text-sm hover:bg-gray-50">
              下一页
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- 上传文章模态框 -->
    <div v-if="showUploadModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-xl p-6 w-full max-w-2xl mx-4">
        <div class="flex items-center justify-between mb-4">
          <h3 class="text-lg font-semibold">上传新资料</h3>
          <button @click="showUploadModal = false" class="text-gray-400 hover:text-gray-600">
            <i class="fas fa-times"></i>
          </button>
        </div>
        
        <div class="space-y-4">
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">资料标题</label>
            <input v-model="newArticle.title" type="text" class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary" placeholder="请输入资料标题">
          </div>
          
          <div class="grid grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">分类</label>
              <select v-model="newArticle.category" class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary">
                <option value="technology">技术文章</option>
                <option value="news">新闻资讯</option>
                <option value="tutorial">教程指南</option>
                <option value="research">研究报告</option>
              </select>
            </div>
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">状态</label>
              <select v-model="newArticle.status" class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary">
                <option value="draft">草稿</option>
                <option value="pending">待审核</option>
              </select>
            </div>
          </div>
          
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">资料内容</label>
            <textarea 
              v-model="newArticle.content" 
              rows="6" 
              class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary"
              placeholder="请输入资料内容..."
            ></textarea>
          </div>
          
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">上传文件</label>
            <div class="border-2 border-dashed border-gray-300 rounded-lg p-4 text-center">
              <i class="fas fa-cloud-upload-alt text-gray-400 text-2xl mb-2"></i>
              <p class="text-sm text-gray-600">拖拽文件到此处或点击上传</p>
              <input type="file" class="hidden" @change="handleFileUpload">
            </div>
          </div>
        </div>
        
        <div class="flex justify-end space-x-3 mt-6">
          <button @click="showUploadModal = false" class="px-4 py-2 border border-gray-300 rounded-lg text-sm font-medium text-gray-700 hover:bg-gray-50">
            取消
          </button>
          <button @click="uploadArticle" class="px-4 py-2 bg-primary text-white rounded-lg text-sm font-medium hover:bg-primary/90">
            上传资料
          </button>
        </div>
      </div>
    </div>
  </Layout>
</template>

<script>
import Layout from '../components/Layout.vue'

export default {
  name: 'ContentManagement',
  components: {
    Layout
  },
  data() {
    return {
      showUploadModal: false,
      searchQuery: '',
      statusFilter: '',
      categoryFilter: '',
      sortBy: 'views',
      sortOrder: 'desc',
      newArticle: {
        title: '',
        category: 'technology',
        status: 'draft',
        content: ''
      },
      articles: [
        {
          id: 1,
          title: 'Vue 3 响应式系统原理详解',
          author: '张工',
          category: 'technology',
          status: 'published',
          views: 24567,
          publishDate: '2024-01-15'
        },
        {
          id: 2,
          title: '人工智能在医疗领域的应用',
          author: '李医生',
          category: 'research',
          status: 'published',
          views: 15678,
          publishDate: '2024-01-14'
        },
        {
          id: 3,
          title: '前端性能优化最佳实践',
          author: '王工',
          category: 'tutorial',
          status: 'published',
          views: 31245,
          publishDate: '2024-01-13'
        },
        {
          id: 4,
          title: '公司2024年度发展规划',
          author: '赵总',
          category: 'news',
          status: 'pending',
          views: 0,
          publishDate: '2024-01-12'
        },
        {
          id: 5,
          title: '微服务架构设计与实现',
          author: '陈工',
          category: 'technology',
          status: 'draft',
          views: 0,
          publishDate: '2024-01-11'
        }
      ]
    }
  },
  computed: {
    filteredArticles() {
      let filtered = this.articles
      
      // 搜索过滤
      if (this.searchQuery) {
        filtered = filtered.filter(article => 
          article.title.toLowerCase().includes(this.searchQuery.toLowerCase()) ||
          article.author.toLowerCase().includes(this.searchQuery.toLowerCase())
        )
      }
      
      // 状态过滤
      if (this.statusFilter) {
        filtered = filtered.filter(article => article.status === this.statusFilter)
      }
      
      // 分类过滤
      if (this.categoryFilter) {
        filtered = filtered.filter(article => article.category === this.categoryFilter)
      }
      
      // 排序
      filtered.sort((a, b) => {
        if (this.sortBy === 'views') {
          return this.sortOrder === 'asc' ? a.views - b.views : b.views - a.views
        } else if (this.sortBy === 'date') {
          return this.sortOrder === 'asc' 
            ? new Date(a.publishDate) - new Date(b.publishDate)
            : new Date(b.publishDate) - new Date(a.publishDate)
        } else {
          return this.sortOrder === 'asc' 
            ? a.title.localeCompare(b.title)
            : b.title.localeCompare(a.title)
        }
      })
      
      return filtered
    },
    totalArticles() {
      return this.articles.length
    },
    totalViews() {
      return this.articles.reduce((sum, article) => sum + article.views, 0)
    },
    averageViews() {
      return this.totalArticles > 0 ? Math.round(this.totalViews / this.totalArticles) : 0
    },
    approvalRate() {
      const publishedArticles = this.articles.filter(article => article.status === 'published')
      return this.totalArticles > 0 ? Math.round((publishedArticles.length / this.totalArticles) * 100) : 0
    }
  },
  methods: {
    formatNumber(num) {
      if (num >= 1000000) {
        return (num / 1000000).toFixed(1) + 'M'
      } else if (num >= 1000) {
        return (num / 1000).toFixed(1) + 'K'
      }
      return num.toString()
    },
    formatDate(dateString) {
      const date = new Date(dateString)
      return date.toLocaleDateString('zh-CN')
    },
    getCategoryClass(category) {
      const classes = {
        technology: 'bg-blue-100 text-blue-800',
        news: 'bg-green-100 text-green-800',
        tutorial: 'bg-purple-100 text-purple-800',
        research: 'bg-orange-100 text-orange-800'
      }
      return classes[category] || 'bg-gray-100 text-gray-800'
    },
    getCategoryLabel(category) {
      const labels = {
        technology: '技术文章',
        news: '新闻资讯',
        tutorial: '教程指南',
        research: '研究报告'
      }
      return labels[category] || category
    },
    getStatusClass(status) {
      const classes = {
        published: 'bg-green-100 text-green-800',
        draft: 'bg-yellow-100 text-yellow-800',
        pending: 'bg-blue-100 text-blue-800',
        rejected: 'bg-red-100 text-red-800'
      }
      return classes[status] || 'bg-gray-100 text-gray-800'
    },
    getStatusLabel(status) {
      const labels = {
        published: '已发布',
        draft: '草稿',
        pending: '待审核',
        rejected: '已拒绝'
      }
      return labels[status] || status
    },
    viewArticle(article) {
      alert(`查看文章: ${article.title}`)
    },
    editArticle(article) {
      alert(`编辑文章: ${article.title}`)
    },
    deleteArticle(article) {
      if (confirm(`确定要删除资料"${article.title}"吗？`)) {
        const index = this.articles.findIndex(a => a.id === article.id)
        if (index > -1) {
          this.articles.splice(index, 1)
        }
      }
    },
    
    refreshData() {
      // 模拟数据刷新
      this.searchQuery = ''
      this.statusFilter = ''
      this.categoryFilter = ''
      this.sortBy = 'views'
      this.sortOrder = 'desc'
      
      // 这里可以添加API调用，暂时使用模拟数据
      alert('数据已刷新')
    },
    handleFileUpload(event) {
      const file = event.target.files[0]
      if (file) {
        alert(`已选择文件: ${file.name}`)
      }
    },
    uploadArticle() {
      if (!this.newArticle.title.trim()) {
        alert('请输入资料标题')
        return
      }
      
      const newId = Math.max(...this.articles.map(a => a.id), 0) + 1
      this.articles.unshift({
        id: newId,
        title: this.newArticle.title,
        author: '当前用户',
        category: this.newArticle.category,
        status: this.newArticle.status,
        views: 0,
        publishDate: new Date().toISOString().split('T')[0]
      })
      
      this.showUploadModal = false
      this.resetNewArticle()
      alert('资料上传成功！')
    },
    resetNewArticle() {
      this.newArticle = {
        title: '',
        category: 'technology',
        status: 'draft',
        content: ''
      }
    }
  }
}
</script>

<style scoped>
/* 添加自定义样式 */
.metric-card {
  background: linear-gradient(135deg, #ffffff 0%, #f8fafc 100%);
  border: 1px solid #e5e7eb;
}

.metric-card:hover {
  border-color: #6366f1;
}

.card-hover:hover {
  box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -1px rgba(0, 0, 0, 0.06);
  transform: translateY(-1px);
  transition: all 0.2s ease-in-out;
}
</style>