export function scoreLevel(total) {
  if (total === null || total === undefined) return '未录入'
  const t = Number(total)
  if (t >= 90) return '优秀'
  if (t >= 80) return '良好'
  if (t >= 70) return '中等'
  if (t >= 60) return '及格'
  return '不及格'
}

export function scoreTagType(total) {
  if (total === null || total === undefined) return 'info'
  const t = Number(total)
  if (t >= 90) return 'success'
  if (t >= 80) return 'primary'
  if (t >= 70) return ''
  if (t >= 60) return 'warning'
  return 'danger'
}

export function scoreStatusLabel(status) {
  if (status === 1) return '暂存未发布'
  if (status === 2) return '已发布'
  return '未录入'
}

export function scoreStatusType(status) {
  if (status === 1) return 'warning'
  if (status === 2) return 'success'
  return 'info'
}