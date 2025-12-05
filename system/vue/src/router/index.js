import {createRouter, createWebHistory} from 'vue-router'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    {
      path: '/user',
      component: () => import('@/views/user/Layout.vue'),
      redirect: '/user/home',
      children: [
        { path: 'home', component: () => import('@/views/user/Home.vue')},
        { path: 'profile', component: () => import('@/views/user/Profile.vue')},
        { path: 'security', component: () => import('@/views/user/Security.vue')},
        { path: 'devices', component: () => import('@/views/user/Devices.vue')},
        { path: 'packages', component: () => import('@/views/user/Package.vue')},
        { path: 'payments', component: () => import('@/views/user/Payments.vue')}
      ]
    },
    {
      path: '/admin',
      component: () => import('@/views/Manager.vue'),
      redirect: '/admin/home',
      children: [
        { path: 'home', component: () => import('@/views/manager/Home.vue')},
        { path: 'person', component: () => import('@/views/manager/Person.vue')},
        { path: 'password', component: () => import('@/views/manager/Password.vue')},
        { path: 'admin', component: () => import('@/views/manager/Admin.vue')},
        { path: 'user', component: () => import('@/views/manager/User.vue')},
        { path: 'package', component: () => import('@/views/manager/Package.vue')},
        { path: 'notice', component: () => import('@/views/manager/Notice.vue')},
        { path: 'log', component: () => import('@/views/manager/Log.vue')}
      ]
    },
    { path: '/login', component: () => import('@/views/Login.vue')},
    { path: '/register', component: () => import('@/views/Register.vue')},
    { path: '/', redirect: '/login' }
  ]
})

export default router
