<template>
  <div id="app">
    <router-view />
  </div>
</template>

<script>
import { useAuthStore } from './stores/auth'

export default {
  name: 'App',
  setup() {
    const authStore = useAuthStore()
    
    // 初始化认证状态
    authStore.initializeAuth()
    
    return {
      authStore
    }
  }
}
</script>

<style>
/* 全局样式 */
#app {
  min-height: 100vh;
}
</style>