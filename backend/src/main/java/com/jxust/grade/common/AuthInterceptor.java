package com.jxust.grade.common;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import org.springframework.web.method.HandlerMethod;
import org.springframework.web.servlet.HandlerInterceptor;

import java.util.Arrays;

/**
 * 登录认证与角色鉴权拦截器
 */
@Component
@RequiredArgsConstructor
public class AuthInterceptor implements HandlerInterceptor {

    private final JwtUtil jwtUtil;

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
        if ("OPTIONS".equalsIgnoreCase(request.getMethod())) {
            return true;
        }
        String auth = request.getHeader("Authorization");
        if (auth == null || !auth.startsWith("Bearer ")) {
            writeError(response, 401, "未登录，请先登录");
            return false;
        }
        LoginUser user;
        try {
            user = jwtUtil.parse(auth.substring(7));
        } catch (Exception e) {
            writeError(response, 401, "登录已过期，请重新登录");
            return false;
        }
        UserContext.set(user);

        if (handler instanceof HandlerMethod hm) {
            RequireRole require = hm.getMethodAnnotation(RequireRole.class);
            if (require == null) {
                require = hm.getBeanType().getAnnotation(RequireRole.class);
            }
            if (require != null && Arrays.stream(require.value()).noneMatch(r -> r.equals(user.getRole()))) {
                writeError(response, 403, "无权限访问该资源");
                return false;
            }
        }
        return true;
    }

    @Override
    public void afterCompletion(HttpServletRequest request, HttpServletResponse response, Object handler, Exception ex) {
        UserContext.clear();
    }

    private void writeError(HttpServletResponse response, int code, String message) throws Exception {
        response.setStatus(200);
        response.setContentType("application/json;charset=UTF-8");
        response.getWriter().write("{\"code\":" + code + ",\"message\":\"" + message + "\",\"data\":null}");
    }
}