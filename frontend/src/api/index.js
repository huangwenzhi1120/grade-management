import http from './http'

export const authApi = {
  login: (data) => http.post('/auth/login', data),
  me: () => http.get('/auth/me'),
  changePassword: (data) => http.put('/auth/password', data)
}

export const statsApi = {
  overview: () => http.get('/stats/overview')
}

export const majorApi = {
  list: () => http.get('/majors'),
  page: (params) => http.get('/majors/page', { params }),
  create: (data) => http.post('/majors', data),
  update: (id, data) => http.put(`/majors/${id}`, data),
  remove: (id) => http.delete(`/majors/${id}`)
}

export const classApi = {
  page: (params) => http.get('/classes/page', { params }),
  all: () => http.get('/classes'),
  create: (data) => http.post('/classes', data),
  update: (id, data) => http.put(`/classes/${id}`, data),
  remove: (id) => http.delete(`/classes/${id}`)
}

export const studentApi = {
  page: (params) => http.get('/students', { params }),
  create: (data) => http.post('/students', data),
  update: (id, data) => http.put(`/students/${id}`, data),
  remove: (id) => http.delete(`/students/${id}`)
}

export const teacherApi = {
  page: (params) => http.get('/teachers', { params }),
  all: () => http.get('/teachers/all'),
  create: (data) => http.post('/teachers', data),
  update: (id, data) => http.put(`/teachers/${id}`, data),
  remove: (id) => http.delete(`/teachers/${id}`)
}

export const courseApi = {
  page: (params) => http.get('/courses/page', { params }),
  all: () => http.get('/courses'),
  create: (data) => http.post('/courses', data),
  update: (id, data) => http.put(`/courses/${id}`, data),
  remove: (id) => http.delete(`/courses/${id}`)
}

export const teachingClassApi = {
  page: (params) => http.get('/teaching-classes', { params }),
  semesters: () => http.get('/teaching-classes/semesters'),
  detail: (id) => http.get(`/teaching-classes/${id}`),
  create: (data) => http.post('/teaching-classes', data),
  update: (id, data) => http.put(`/teaching-classes/${id}`, data),
  remove: (id) => http.delete(`/teaching-classes/${id}`)
}

export const selectionApi = {
  page: (params) => http.get('/selections/page', { params }),
  mine: () => http.get('/selections/mine'),
  select: (teachingClassId) => http.post('/selections', { teachingClassId }),
  drop: (id) => http.delete(`/selections/${id}`),
  adminRemove: (id) => http.delete(`/selections/admin/${id}`)
}

export const scoreApi = {
  entryList: (tcId) => http.get(`/scores/entry/${tcId}`),
  saveBatch: (data) => http.post('/scores/batch', data),
  publish: (tcId) => http.post(`/scores/publish/${tcId}`),
  revoke: (tcId) => http.post(`/scores/revoke/${tcId}`),
  page: (params) => http.get('/scores/page', { params }),
  my: () => http.get('/scores/my'),
  stats: (tcId) => http.get(`/scores/stats/${tcId}`)
}