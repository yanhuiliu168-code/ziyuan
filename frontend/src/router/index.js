import { createRouter, createWebHistory } from 'vue-router'

const routes = [
  { path: '/', name: 'Home', component: () => import('@/views/Home.vue'), meta: { title: '静叙集录 - 精选创意素材与效率工具分享' } },
  { path: '/resources', name: 'ResourceList', component: () => import('@/views/ResourceList.vue'), meta: { title: '全部内容 - 静叙集录' } },
  { path: '/resource/:id', name: 'ResourceDetail', component: () => import('@/views/ResourceDetail.vue'), meta: { title: '内容详情 - 静叙集录' } },
  { path: '/category/:id', name: 'Category', component: () => import('@/views/ResourceList.vue'), props: true, meta: { title: '分类浏览 - 静叙集录' } },
  { path: '/tag/:id', name: 'Tag', component: () => import('@/views/ResourceList.vue'), props: true, meta: { title: '标签筛选 - 静叙集录' } },
  { path: '/search', name: 'Search', component: () => import('@/views/Search.vue'), meta: { title: '站内搜索 - 静叙集录' } },
  { path: '/page/:slug', name: 'Page', component: () => import('@/views/SinglePage.vue'), meta: { title: '站点信息 - 静叙集录' } },
  
  { path: '/admin/login', name: 'AdminLogin', component: () => import('@/views/admin/Login.vue'), meta: { title: '后台登录 - 静叙集录' } },
  {
    path: '/admin',
    component: () => import('@/views/admin/AdminLayout.vue'),
    meta: { requiresAuth: true },
    children: [
      { path: '', redirect: '/admin/dashboard' },
      { path: 'dashboard', name: 'AdminDashboard', component: () => import('@/views/admin/Dashboard.vue') },
      { path: 'resources', name: 'AdminResources', component: () => import('@/views/admin/Resources.vue') },
      { path: 'resource/create', name: 'AdminResourceCreate', component: () => import('@/views/admin/ResourceEdit.vue') },
      { path: 'resource/:id/edit', name: 'AdminResourceEdit', component: () => import('@/views/admin/ResourceEdit.vue'), props: true },
      { path: 'categories', name: 'AdminCategories', component: () => import('@/views/admin/Categories.vue') },
      { path: 'tags', name: 'AdminTags', component: () => import('@/views/admin/Tags.vue') },
      { path: 'comments', name: 'AdminComments', component: () => import('@/views/admin/Comments.vue') },
      { path: 'pages', name: 'AdminPages', component: () => import('@/views/admin/Pages.vue') },
      { path: 'nav', name: 'AdminNav', component: () => import('@/views/admin/Nav.vue') },
      { path: 'ad-cards', name: 'AdminAdCards', component: () => import('@/views/admin/AdCards.vue') },
      { path: 'links', name: 'AdminLinks', component: () => import('@/views/admin/Links.vue') },
      { path: 'settings', name: 'AdminSettings', component: () => import('@/views/admin/Settings.vue') },
      { path: 'admins', name: 'AdminAdmins', component: () => import('@/views/admin/Admins.vue') }
    ]
  },
  { path: '/:pathMatch(.*)*', redirect: '/' }
]

const router = createRouter({
  history: createWebHistory(),
  routes,
  scrollBehavior() { return { top: 0 } }
})

router.beforeEach((to, from, next) => {
  if (to.meta.requiresAuth && !localStorage.getItem('admin_token')) {
    next('/admin/login')
  } else {
    next()
  }
})

router.afterEach((to) => {
  if (to.meta?.title) {
    document.title = to.meta.title
  }
})

export default router
