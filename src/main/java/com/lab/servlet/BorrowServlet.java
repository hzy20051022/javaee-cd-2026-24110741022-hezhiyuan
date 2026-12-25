package com.lab.servlet;

import com.lab.dao.BorrowDAO;
import com.lab.dao.EquipmentDAO;
import com.lab.dao.UserDAO;
import com.lab.entity.Borrow;
import com.lab.entity.Equipment;
import com.lab.entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/borrow/*")
public class BorrowServlet extends HttpServlet {

    private final BorrowDAO borrowDAO = new BorrowDAO();
    private final EquipmentDAO equipmentDAO = new EquipmentDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        doPost(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        if (pathInfo == null || pathInfo.equals("/")) pathInfo = "/list";
        switch (pathInfo) {
            case "/list": list(req, resp); break;
            case "/my": myList(req, resp); break;
            case "/add": addForm(req, resp); break;
            case "/save": save(req, resp); break;
            case "/cancel": cancel(req, resp); break;
            default: list(req, resp); break;
        }
    }

    private void list(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // 全部借用记录仅管理员可见，学生访问回落至「我的借用」
        HttpSession session = req.getSession(false);
        User loginUser = session != null ? (User) session.getAttribute("loginUser") : null;
        if (loginUser == null || loginUser.getRole() != 1) {
            resp.sendRedirect(req.getContextPath() + "/borrow/my");
            return;
        }
        List<Borrow> list = borrowDAO.findAll();
        fillDetails(list);
        req.setAttribute("borrowList", list);
        req.getRequestDispatcher("/WEB-INF/jsp/borrow/list.jsp").forward(req, resp);
    }

    private void myList(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = session != null ? (User) session.getAttribute("loginUser") : null;
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        List<Borrow> list = borrowDAO.findByUserId(user.getId());
        fillDetails(list);
        req.setAttribute("borrowList", list);
        req.getRequestDispatcher("/WEB-INF/jsp/borrow/my.jsp").forward(req, resp);
    }

    private void addForm(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        List<Equipment> available = equipmentDAO.findAvailable();
        req.setAttribute("availableList", available);
        String equipmentId = req.getParameter("equipmentId");
        if (equipmentId != null && !equipmentId.isEmpty()) {
            req.setAttribute("defaultEquipmentId", equipmentId);
        }
        req.getRequestDispatcher("/WEB-INF/jsp/borrow/form.jsp").forward(req, resp);
    }

    private void save(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = session != null ? (User) session.getAttribute("loginUser") : null;
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        Integer equipmentId = parseId(req.getParameter("equipmentId"));
        LocalDate borrowDate = parseDate(req.getParameter("borrowDate"));
        LocalDate expectedReturnDate = parseDate(req.getParameter("expectedReturnDate"));
        String purpose = req.getParameter("purpose");

        if (equipmentId == null || borrowDate == null || expectedReturnDate == null) {
            backToForm(req, resp, "请选择设备并填写正确的借用日期与预计归还日期");
            return;
        }
        if (borrowDate.isBefore(LocalDate.now())) {
            backToForm(req, resp, "借用日期不能早于今天");
            return;
        }
        if (expectedReturnDate.isBefore(borrowDate)) {
            backToForm(req, resp, "预计归还日期不能早于借用日期");
            return;
        }
        if (expectedReturnDate.isAfter(borrowDate.plusDays(90))) {
            backToForm(req, resp, "单次借用时长不能超过 90 天");
            return;
        }
        if (purpose == null || purpose.trim().isEmpty()) {
            backToForm(req, resp, "请填写借用用途");
            return;
        }
        if (purpose.trim().length() > 500) {
            backToForm(req, resp, "借用用途不能超过 500 个字符");
            return;
        }

        Equipment eq = equipmentDAO.findById(equipmentId);
        if (eq == null || !eq.isAvailable()) {
            backToForm(req, resp, "该设备当前不可借用");
            return;
        }
        if (borrowDAO.existsActive(user.getId(), equipmentId)) {
            backToForm(req, resp, "你已提交过该设备的借用申请且尚未结束，请勿重复提交");
            return;
        }

        Borrow borrow = new Borrow();
        borrow.setUserId(user.getId());
        borrow.setEquipmentId(equipmentId);
        borrow.setBorrowDate(borrowDate);
        borrow.setExpectedReturnDate(expectedReturnDate);
        borrow.setPurpose(purpose.trim());
        borrow.setStatus(0);

        if (borrowDAO.add(borrow)) {
            resp.sendRedirect(req.getContextPath() + "/borrow/my");
        } else {
            backToForm(req, resp, "申请失败，请稍后再试");
        }
    }

    private void backToForm(HttpServletRequest req, HttpServletResponse resp, String msg)
            throws ServletException, IOException {
        req.setAttribute("msg", msg);
        req.setAttribute("availableList", equipmentDAO.findAvailable());
        String equipmentId = req.getParameter("equipmentId");
        if (equipmentId != null && !equipmentId.isEmpty()) {
            req.setAttribute("defaultEquipmentId", equipmentId);
        }
        req.getRequestDispatcher("/WEB-INF/jsp/borrow/form.jsp").forward(req, resp);
    }

    private void cancel(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User user = session != null ? (User) session.getAttribute("loginUser") : null;
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        Integer id = parseId(req.getParameter("id"));
        if (id != null) {
            Borrow borrow = borrowDAO.findById(id);
            if (borrow != null && borrow.getUserId().equals(user.getId()) && borrow.canCancel()) {
                borrowDAO.updateStatus(id, 3);
            }
        }
        resp.sendRedirect(req.getContextPath() + "/borrow/my");
    }

    private Integer parseId(String raw) {
        try {
            return raw == null ? null : Integer.valueOf(raw.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private LocalDate parseDate(String raw) {
        try {
            return raw == null || raw.trim().isEmpty() ? null : LocalDate.parse(raw.trim());
        } catch (Exception e) {
            return null;
        }
    }

    private void fillDetails(List<Borrow> list) {
        if (list == null) return;
        for (Borrow b : list) {
            b.setUser(userDAO.findById(b.getUserId()));
            b.setEquipment(equipmentDAO.findById(b.getEquipmentId()));
        }
    }
}
