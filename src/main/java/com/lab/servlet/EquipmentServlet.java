package com.lab.servlet;

import com.lab.dao.EquipmentDAO;
import com.lab.entity.Equipment;
import com.lab.entity.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.TreeSet;

@WebServlet("/equipment/*")
public class EquipmentServlet extends HttpServlet {

    private final EquipmentDAO equipmentDAO = new EquipmentDAO();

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
            case "/add": addForm(req, resp); break;
            case "/save": save(req, resp); break;
            case "/edit": editForm(req, resp); break;
            case "/update": update(req, resp); break;
            case "/delete": delete(req, resp); break;
            default: list(req, resp); break;
        }
    }

    private void list(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        List<Equipment> all = equipmentDAO.findAll();
        if (all == null) all = new ArrayList<>();

        int totalCount = all.size();
        int availableCount = 0, borrowedCount = 0, repairCount = 0;
        TreeSet<String> categories = new TreeSet<>();
        for (Equipment e : all) {
            if (e.getStatus() != null) {
                if (e.getStatus() == 0) availableCount++;
                else if (e.getStatus() == 1) borrowedCount++;
                else if (e.getStatus() == 2) repairCount++;
            }
            if (e.getCategory() != null && !e.getCategory().trim().isEmpty()) {
                categories.add(e.getCategory().trim());
            }
        }

        String keyword = trim(req.getParameter("search"));
        String category = trim(req.getParameter("category"));
        String status = trim(req.getParameter("status"));

        List<Equipment> filtered = new ArrayList<>();
        for (Equipment e : all) {
            if (!keyword.isEmpty()) {
                String haystack = (nullToEmpty(e.getName()) + " " + nullToEmpty(e.getCategory()) + " "
                        + nullToEmpty(e.getModel()) + " " + nullToEmpty(e.getLocation()) + " "
                        + nullToEmpty(e.getDescription())).toLowerCase();
                if (!haystack.contains(keyword.toLowerCase())) continue;
            }
            if (!category.isEmpty() && !category.equals(e.getCategory())) continue;
            if (!status.isEmpty() && !status.equals(String.valueOf(e.getStatus()))) continue;
            filtered.add(e);
        }

        req.setAttribute("equipmentList", filtered);
        req.setAttribute("totalCount", totalCount);
        req.setAttribute("availableCount", availableCount);
        req.setAttribute("borrowedCount", borrowedCount);
        req.setAttribute("repairCount", repairCount);
        req.setAttribute("categories", categories);
        req.setAttribute("keyword", keyword);
        req.setAttribute("selectedCategory", category);
        req.setAttribute("selectedStatus", status);
        req.getRequestDispatcher("/WEB-INF/jsp/equipment/list.jsp").forward(req, resp);
    }

    private void addForm(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/equipment/list");
            return;
        }
        req.getRequestDispatcher("/WEB-INF/jsp/equipment/form.jsp").forward(req, resp);
    }

    private void save(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/equipment/list");
            return;
        }
        Equipment eq = buildEquipment(req);
        String error = validate(eq);
        if (error != null) {
            req.setAttribute("msg", error);
            req.setAttribute("equipment", eq);
            req.getRequestDispatcher("/WEB-INF/jsp/equipment/form.jsp").forward(req, resp);
            return;
        }
        if (equipmentDAO.add(eq)) {
            resp.sendRedirect(req.getContextPath() + "/equipment/list?msg=saved");
        } else {
            req.setAttribute("msg", "添加失败，请检查数据库连接后重试");
            req.setAttribute("equipment", eq);
            req.getRequestDispatcher("/WEB-INF/jsp/equipment/form.jsp").forward(req, resp);
        }
    }

    private void editForm(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/equipment/list");
            return;
        }
        Integer id = parseId(req.getParameter("id"));
        if (id == null) {
            resp.sendRedirect(req.getContextPath() + "/equipment/list?msg=notfound");
            return;
        }
        Equipment eq = equipmentDAO.findById(id);
        if (eq == null) {
            resp.sendRedirect(req.getContextPath() + "/equipment/list?msg=notfound");
            return;
        }
        req.setAttribute("equipment", eq);
        req.getRequestDispatcher("/WEB-INF/jsp/equipment/form.jsp").forward(req, resp);
    }

    private void update(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/equipment/list");
            return;
        }
        Integer id = parseId(req.getParameter("id"));
        if (id == null) {
            resp.sendRedirect(req.getContextPath() + "/equipment/list?msg=notfound");
            return;
        }
        Equipment eq = buildEquipment(req);
        eq.setId(id);
        String error = validate(eq);
        if (error != null) {
            req.setAttribute("msg", error);
            req.setAttribute("equipment", eq);
            req.getRequestDispatcher("/WEB-INF/jsp/equipment/form.jsp").forward(req, resp);
            return;
        }
        if (equipmentDAO.update(eq)) {
            resp.sendRedirect(req.getContextPath() + "/equipment/list?msg=updated");
        } else {
            req.setAttribute("msg", "更新失败，设备可能已被删除");
            req.setAttribute("equipment", eq);
            req.getRequestDispatcher("/WEB-INF/jsp/equipment/form.jsp").forward(req, resp);
        }
    }

    private void delete(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/equipment/list");
            return;
        }
        Integer id = parseId(req.getParameter("id"));
        if (id == null) {
            resp.sendRedirect(req.getContextPath() + "/equipment/list?msg=notfound");
            return;
        }
        boolean ok = equipmentDAO.delete(id);
        resp.sendRedirect(req.getContextPath() + "/equipment/list?msg=" + (ok ? "deleted" : "delete_error"));
    }

    private Equipment buildEquipment(HttpServletRequest req) {
        Equipment eq = new Equipment();
        eq.setName(trim(req.getParameter("name")));
        eq.setCategory(trim(req.getParameter("category")));
        eq.setModel(trim(req.getParameter("model")));
        eq.setLocation(trim(req.getParameter("location")));
        eq.setDescription(trim(req.getParameter("description")));
        String statusStr = trim(req.getParameter("status"));
        try {
            int status = statusStr.isEmpty() ? 0 : Integer.parseInt(statusStr);
            eq.setStatus(status >= 0 && status <= 2 ? status : 0);
        } catch (NumberFormatException e) {
            eq.setStatus(0);
        }
        return eq;
    }

    private String validate(Equipment eq) {
        if (eq.getName().isEmpty()) return "设备名称不能为空";
        if (eq.getName().length() > 100) return "设备名称不能超过 100 个字符";
        if (eq.getCategory().length() > 50) return "设备类别不能超过 50 个字符";
        if (eq.getModel().length() > 100) return "设备型号不能超过 100 个字符";
        if (eq.getLocation().length() > 100) return "存放位置不能超过 100 个字符";
        if (eq.getDescription().length() > 500) return "设备描述不能超过 500 个字符";
        return null;
    }

    private boolean isAdmin(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        User user = session != null ? (User) session.getAttribute("loginUser") : null;
        return user != null && user.isAdmin();
    }

    private Integer parseId(String raw) {
        try {
            return raw == null ? null : Integer.valueOf(raw.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private String nullToEmpty(String s) {
        return s == null ? "" : s;
    }
}
