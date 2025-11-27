import { createRouter, createWebHistory } from 'vue-router'

// 页面组件
import Login from '../views/Login.vue'
import Dashboard from '../views/Dashboard.vue'
import UserManagement from '../views/UserManagement.vue'
import ContentReview from '../views/ContentReview.vue'
import DataAnalytics from '../views/DataAnalytics.vue'
import SystemSettings from '../views/SystemSettings.vue'
import OperationLog from '../views/OperationLog.vue'
import PersonalCenter from '../views/PersonalCenter.vue'
import ContentManagement from '../views/ContentManagement.vue'

const routes = [
  {
    path: '/',
    redirect: '/login'
  },
  {
    path: '/login',
    name: 'Login',
    component: Login,
    meta: {
      requiresAuth: false
    }
  },
  {
    path: '/dashboard',
    name: 'Dashboard',
    component: Dashboard,
    meta: {
      requiresAuth: true,
      title: '仪表盘'
    }
  },
  {
    path: '/user-management',
    name: 'UserManagement',
    component: UserManagement,
    meta: {
      requiresAuth: true,
      title: '用户管理'
    }
  },
  {
    path: '/content-review',
    name: 'ContentReview',
    component: ContentReview,
    meta: {
      requiresAuth: true,
      title: '内容审核'
    }
  },
  {
    path: '/data-analytics',
    name: 'DataAnalytics',
    component: DataAnalytics,
    meta: {
      requiresAuth: true,
      title: '数据分析'
    }
  },
  {
    path: '/system-settings',
    name: 'SystemSettings',
    component: SystemSettings,
    meta: {
      requiresAuth: true,
      title: '系统设置'
    }
  },
  {
    path: '/operation-log',
    name: 'OperationLog',
    component: OperationLog,
    meta: {
      requiresAuth: true,
      title: '操作日志'
    }
  },
  {
    path: '/personal-center',
    name: 'PersonalCenter',
    component: PersonalCenter,
    meta: {
      requiresAuth: true,
      title: '个人中心'
    }
  },
  {
    path: '/content-management',
    name: 'ContentManagement',
    component: ContentManagement,
    meta: {
      requiresAuth: true,
      title: '资料库管理'
    }
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

// 路由守卫
router.beforeEach((to, from, next) => {
  const isAuthenticated = localStorage.getItem('isAuthenticated')
  
  if (to.meta.requiresAuth && !isAuthenticated) {
    next('/login')
  } else if (to.path === '/login' && isAuthenticated) {
    next('/dashboard')
  } else {
    next()
  }
})

export default router