package com.lab.servlet;

import com.lab.dao.UserDAO;
import com.lab.entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    /** 连续口令错误达到该次数即锁定账号 */
    private static final int MAX_FAIL_COUNT = 5;
    /** 锁定时长：15 分钟 */
    private static final long LOCK_MILLIS = 15 * 60 * 1000L;

    private final UserDAO userDAO = new UserDAO();

    /** 账号 → [连续失败次数, 锁定截止毫秒]。单机内存实现，应用重启后计数清零。 */
    private static final Map<String, long[]> FAIL_RECORDS = new ConcurrentHashMap<>();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String username = req.getParameter("username");
        String password = req.getParameter("password");

        if (username == null || password == null || username.trim().isEmpty() || password.trim().isEmpty()) {
            req.setAttribute("msg", "用户名和密码不能为空");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }

        String account = username.trim();
        long now = System.currentTimeMillis();
        long[] record = FAIL_RECORDS.get(account);
        if (record != null && record[1] > now) {
            req.setAttribute("msg", lockMessage(record[1] - now));
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }

        User user = userDAO.login(account, password.trim());

        if (user != null) {
            FAIL_RECORDS.remove(account);
            HttpSession session = req.getSession();
            session.setAttribute("loginUser", user);
            session.setMaxInactiveInterval(30 * 60);
            resp.sendRedirect(req.getContextPath() + "/equipment/list");
        } else {
            boolean locked = recordFailure(account, now);
            req.setAttribute("msg", locked
                    ? lockMessage(LOCK_MILLIS)
                    : "用户名或密码错误（连续错误 " + MAX_FAIL_COUNT + " 次将锁定账号 15 分钟）");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        }
    }

    /** 记录一次失败，返回本次是否触发锁定 */
    private boolean recordFailure(String account, long now) {
        long[] record = FAIL_RECORDS.computeIfAbsent(account, k -> new long[2]);
        synchronized (record) {
            record[0]++;
            if (record[0] >= MAX_FAIL_COUNT) {
                record[0] = 0;
                record[1] = now + LOCK_MILLIS;
                return true;
            }
            return record[1] > now;
        }
    }

    private String lockMessage(long remainMillis) {
        long minutes = Math.max(1, (remainMillis + 59999) / 60000);
        return "连续 " + MAX_FAIL_COUNT + " 次口令错误，账号已锁定，请 " + minutes + " 分钟后再试";
    }
}
