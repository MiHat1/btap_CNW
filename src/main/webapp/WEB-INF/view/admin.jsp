<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Quản trị hệ thống - EnglishHub" scope="request"/>
<%@ include file="fragments/header.jsp" %>

<div class="section-head">
    <div>
        <h1 class="section-title">Bảng điều khiển Quản trị (Admin CRUD)</h1>
        <p class="section-sub">Node: <code><c:out value="${nodeName}"/></code> · HikariCP Pool: <code><c:out value="${poolStats}"/></code></p>
    </div>
</div>

<div class="grid-4" style="margin-bottom:24px;">
    <div class="stat-card">
        <div class="stat-value"><c:out value="${statUsers}"/></div>
        <div class="stat-label">Tài khoản người dùng</div>
    </div>
    <div class="stat-card">
        <div class="stat-value"><c:out value="${statLessons}"/></div>
        <div class="stat-label">Bài học Tiếng Anh</div>
    </div>
    <div class="stat-card">
        <div class="stat-value"><c:out value="${statVocabs}"/> / <c:out value="${statGrammars}"/></div>
        <div class="stat-label">Từ vựng / Ngữ pháp</div>
    </div>
    <div class="stat-card">
        <div class="stat-value"><c:out value="${statQuestions}"/> / <c:out value="${statAttempts}"/></div>
        <div class="stat-label">Câu Quiz / Lượt làm bài</div>
    </div>
</div>

<c:if test="${not empty error}">
    <div class="alert alert-error"><c:out value="${error}"/></div>
</c:if>

<div class="tabs">
    <a href="${pageContext.request.contextPath}/admin?tab=lessons" class="tab-btn ${activeTab == 'lessons' ? 'active' : ''}">1. Bài học (<c:out value="${statLessons}"/>)</a>
    <a href="${pageContext.request.contextPath}/admin?tab=vocabs" class="tab-btn ${activeTab == 'vocabs' ? 'active' : ''}">2. Từ vựng (<c:out value="${statVocabs}"/>)</a>
    <a href="${pageContext.request.contextPath}/admin?tab=grammars" class="tab-btn ${activeTab == 'grammars' ? 'active' : ''}">3. Ngữ pháp (<c:out value="${statGrammars}"/>)</a>
    <a href="${pageContext.request.contextPath}/admin?tab=quizzes" class="tab-btn ${activeTab == 'quizzes' ? 'active' : ''}">4. Câu hỏi Quiz (<c:out value="${statQuestions}"/>)</a>
</div>

<!-- TAB 1: LESSONS CRUD -->
<c:if test="${activeTab == 'lessons'}">
    <div class="grid-2" style="align-items:start;">
        <section class="card">
            <h2 id="lesson-form-title" class="section-title" style="font-size:1.15rem; margin-bottom:14px;">Thêm Bài học Tiếng Anh mới</h2>
            <form id="admin-lesson-form" method="post" action="${pageContext.request.contextPath}/admin">
                <input type="hidden" name="_csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
                <input id="lesson-form-action" type="hidden" name="action" value="createLesson">
                <input id="lesson-form-id" type="hidden" name="id" value="">

                <div class="grid-2">
                    <div class="form-group">
                        <label>Cấp độ (CEFR)</label>
                        <select name="levelCode" class="form-control">
                            <c:forEach var="lvl" items="${availableLevels}">
                                <option value="${lvl}"><c:out value="${lvl}"/></option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Số thứ tự bài</label>
                        <input name="lessonNumber" type="number" min="1" value="1" class="form-control" required>
                    </div>
                </div>
                <div class="form-group">
                    <label>Tiêu đề tiếng Việt</label>
                    <input name="title" type="text" class="form-control" required>
                </div>
                <div class="form-group">
                    <label>Tiêu đề Tiếng Anh</label>
                    <input name="nativeTitle" type="text" class="form-control" placeholder="VD: Travel Conversation" required>
                </div>
                <div class="form-group">
                    <label>Mô tả ngắn</label>
                    <textarea name="description" rows="2" class="form-control" required></textarea>
                </div>
                <div class="form-group">
                    <label>Thời lượng dự kiến (phút)</label>
                    <input name="estimatedMinutes" type="number" min="5" value="20" class="form-control" required>
                </div>
                <div style="display:flex; gap:8px;">
                    <button type="submit" class="btn btn-primary">Lưu bài học</button>
                    <button id="lesson-edit-cancel" type="button" class="btn btn-outline" style="display:none;">Hủy sửa</button>
                </div>
            </form>
        </section>

        <section class="card">
            <h2 class="section-title" style="font-size:1.15rem; margin-bottom:14px;">Danh sách Bài học</h2>
            <div class="table-wrap">
                <table>
                    <thead>
                    <tr>
                        <th>Cấp</th>
                        <th>Bài học</th>
                        <th>Nội dung</th>
                        <th>Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="l" items="${lessons}">
                        <tr>
                            <td><span class="level-pill level-${l.levelCode}"><c:out value="${l.levelCode}"/>-<c:out value="${l.lessonNumber}"/></span></td>
                            <td>
                                <strong><c:out value="${l.title}"/></strong>
                                <div style="font-size:0.8rem; color:var(--text-muted);"><c:out value="${l.nativeTitle}"/></div>
                            </td>
                            <td style="font-size:0.82rem; color:var(--text-muted);">
                                <c:out value="${l.vocabCount}"/> từ · <c:out value="${l.grammarCount}"/> NP · <c:out value="${l.quizCount}"/> Q
                            </td>
                            <td>
                                <div style="display:flex; gap:6px;">
                                    <button type="button" class="btn btn-outline btn-xs"
                                            data-edit-lesson="1"
                                            data-id="${l.id}"
                                            data-level="<c:out value='${l.levelCode}'/>"
                                            data-number="${l.lessonNumber}"
                                            data-title="<c:out value='${l.title}'/>"
                                            data-native="<c:out value='${l.nativeTitle}'/>"
                                            data-desc="<c:out value='${l.description}'/>"
                                            data-minutes="${l.estimatedMinutes}">Sửa</button>
                                    <form method="post" action="${pageContext.request.contextPath}/admin"
                                          data-confirm="Xóa bài học này sẽ xóa toàn bộ từ vựng, ngữ pháp và quiz thuộc bài. Tiếp tục?">
                                        <input type="hidden" name="_csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
                                        <input type="hidden" name="action" value="deleteLesson">
                                        <input type="hidden" name="id" value="${l.id}">
                                        <button type="submit" class="btn btn-danger btn-xs">Xóa</button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </section>
    </div>
</c:if>

<!-- TAB 2: VOCABULARIES CRUD -->
<c:if test="${activeTab == 'vocabs'}">
    <div class="grid-2" style="align-items:start;">
        <section class="card">
            <h2 id="vocab-form-title" class="section-title" style="font-size:1.15rem; margin-bottom:14px;">Thêm Từ vựng Tiếng Anh mới</h2>
            <form id="admin-vocab-form" method="post" action="${pageContext.request.contextPath}/admin">
                <input type="hidden" name="_csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
                <input id="vocab-form-action" type="hidden" name="action" value="createVocab">
                <input id="vocab-form-id" type="hidden" name="id" value="">

                <div class="form-group">
                    <label>Thuộc bài học</label>
                    <select name="lessonId" class="form-control" required>
                        <c:forEach var="l" items="${lessons}">
                            <option value="${l.id}">[<c:out value="${l.levelCode}"/>-<c:out value="${l.lessonNumber}"/>] <c:out value="${l.title}"/></option>
                        </c:forEach>
                    </select>
                </div>
                <div class="grid-2">
                    <div class="form-group">
                        <label>Từ vựng Tiếng Anh</label>
                        <input name="term" type="text" class="form-control" placeholder="VD: Accomplish" required>
                    </div>
                    <div class="form-group">
                        <label>Từ loại</label>
                        <select name="partOfSpeech" class="form-control">
                            <c:forEach var="p" items="${partsOfSpeech}">
                                <option value="${p}"><c:out value="${p}"/></option>
                            </c:forEach>
                        </select>
                    </div>
                </div>
                <div class="grid-2">
                    <div class="form-group">
                        <label>Phiên âm IPA</label>
                        <input name="reading" type="text" class="form-control" placeholder="/əˈkɑːm.plɪʃ/" required>
                    </div>
                    <div class="form-group">
                        <label>Trọng âm</label>
                        <input name="phonetic" type="text" class="form-control" placeholder="uh-KOM-plish">
                    </div>
                </div>
                <div class="form-group">
                    <label>Nghĩa tiếng Việt</label>
                    <input name="meaningVi" type="text" class="form-control" required>
                </div>
                <div class="form-group">
                    <label>Câu ví dụ Tiếng Anh</label>
                    <input name="exampleSentence" type="text" class="form-control">
                </div>
                <div class="form-group">
                    <label>Dịch nghĩa câu ví dụ</label>
                    <input name="exampleVi" type="text" class="form-control">
                </div>
                <div style="display:flex; gap:8px;">
                    <button type="submit" class="btn btn-primary">Lưu từ vựng</button>
                    <button id="vocab-edit-cancel" type="button" class="btn btn-outline" style="display:none;">Hủy sửa</button>
                </div>
            </form>
        </section>

        <section class="card">
            <h2 class="section-title" style="font-size:1.15rem; margin-bottom:14px;">Kho Từ vựng (<c:out value="${vocabularies.size()}"/>)</h2>
            <div class="table-wrap" style="max-height:560px; overflow-y:auto;">
                <table>
                    <thead>
                    <tr>
                        <th>Từ / IPA</th>
                        <th>Nghĩa</th>
                        <th>Bài</th>
                        <th>Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="v" items="${vocabularies}">
                        <tr>
                            <td>
                                <strong><c:out value="${v.term}"/></strong>
                                <div style="font-size:0.8rem; color:var(--primary);"><c:out value="${v.reading}"/></div>
                            </td>
                            <td><c:out value="${v.meaningVi}"/></td>
                            <td><span class="level-pill level-${v.levelCode}"><c:out value="${v.levelCode}"/></span></td>
                            <td>
                                <div style="display:flex; gap:5px;">
                                    <button type="button" class="btn btn-outline btn-xs"
                                            data-edit-vocab="1"
                                            data-id="${v.id}"
                                            data-lesson-id="${v.lessonId}"
                                            data-term="<c:out value='${v.term}'/>"
                                            data-reading="<c:out value='${v.reading}'/>"
                                            data-phonetic="<c:out value='${v.phonetic}'/>"
                                            data-meaning="<c:out value='${v.meaningVi}'/>"
                                            data-pos="<c:out value='${v.partOfSpeech}'/>"
                                            data-example="<c:out value='${v.exampleSentence}'/>"
                                            data-example-vi="<c:out value='${v.exampleVi}'/>">Sửa</button>
                                    <form method="post" action="${pageContext.request.contextPath}/admin" data-confirm="Xóa từ vựng này?">
                                        <input type="hidden" name="_csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
                                        <input type="hidden" name="action" value="deleteVocab">
                                        <input type="hidden" name="id" value="${v.id}">
                                        <button type="submit" class="btn btn-danger btn-xs">Xóa</button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </section>
    </div>
</c:if>

<!-- TAB 3: GRAMMARS CRUD -->
<c:if test="${activeTab == 'grammars'}">
    <div class="grid-2" style="align-items:start;">
        <section class="card">
            <h2 class="section-title" style="font-size:1.15rem; margin-bottom:14px;">Thêm Cấu trúc Ngữ pháp mới</h2>
            <form method="post" action="${pageContext.request.contextPath}/admin">
                <input type="hidden" name="_csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
                <input type="hidden" name="action" value="createGrammar">

                <div class="form-group">
                    <label>Thuộc bài học</label>
                    <select name="lessonId" class="form-control" required>
                        <c:forEach var="l" items="${lessons}">
                            <option value="${l.id}">[<c:out value="${l.levelCode}"/>-<c:out value="${l.lessonNumber}"/>] <c:out value="${l.title}"/></option>
                        </c:forEach>
                    </select>
                </div>
                <div class="form-group">
                    <label>Công thức / Cấu trúc</label>
                    <input name="pattern" type="text" class="form-control" placeholder="VD: S + have/has + V3" required>
                </div>
                <div class="form-group">
                    <label>Ý nghĩa ngắn gọn</label>
                    <input name="meaningVi" type="text" class="form-control" required>
                </div>
                <div class="form-group">
                    <label>Giải thích cách dùng</label>
                    <textarea name="explanation" rows="3" class="form-control" required></textarea>
                </div>
                <div class="form-group">
                    <label>Câu ví dụ Tiếng Anh</label>
                    <input name="exampleSentence" type="text" class="form-control" required>
                </div>
                <div class="form-group">
                    <label>Dịch nghĩa ví dụ</label>
                    <input name="exampleVi" type="text" class="form-control" required>
                </div>
                <button type="submit" class="btn btn-primary">Lưu ngữ pháp</button>
            </form>
        </section>

        <section class="card">
            <h2 class="section-title" style="font-size:1.15rem; margin-bottom:14px;">Danh sách Ngữ pháp (<c:out value="${grammars.size()}"/>)</h2>
            <div class="table-wrap" style="max-height:560px; overflow-y:auto;">
                <table>
                    <thead>
                    <tr>
                        <th>Cấp</th>
                        <th>Cấu trúc &amp; Nghĩa</th>
                        <th>Xóa</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="g" items="${grammars}">
                        <tr>
                            <td><span class="level-pill level-${g.levelCode}"><c:out value="${g.levelCode}"/></span></td>
                            <td>
                                <strong style="color:var(--primary);"><c:out value="${g.pattern}"/></strong>
                                <div style="font-size:0.84rem; color:var(--text-muted);"><c:out value="${g.meaningVi}"/></div>
                            </td>
                            <td>
                                <form method="post" action="${pageContext.request.contextPath}/admin" data-confirm="Xóa cấu trúc ngữ pháp này?">
                                    <input type="hidden" name="_csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
                                    <input type="hidden" name="action" value="deleteGrammar">
                                    <input type="hidden" name="id" value="${g.id}">
                                    <button type="submit" class="btn btn-danger btn-xs">Xóa</button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </section>
    </div>
</c:if>

<!-- TAB 4: QUIZ QUESTIONS CRUD -->
<c:if test="${activeTab == 'quizzes'}">
    <div class="grid-2" style="align-items:start;">
        <section class="card">
            <h2 class="section-title" style="font-size:1.15rem; margin-bottom:14px;">Thêm Câu hỏi Quiz mới</h2>
            <form method="post" action="${pageContext.request.contextPath}/admin">
                <input type="hidden" name="_csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
                <input type="hidden" name="action" value="createQuiz">

                <div class="form-group">
                    <label>Thuộc bài học</label>
                    <select name="lessonId" class="form-control" required>
                        <c:forEach var="l" items="${lessons}">
                            <option value="${l.id}">[<c:out value="${l.levelCode}"/>-<c:out value="${l.lessonNumber}"/>] <c:out value="${l.title}"/></option>
                        </c:forEach>
                    </select>
                </div>
                <div class="form-group">
                    <label>Nội dung câu hỏi</label>
                    <textarea name="questionText" rows="2" class="form-control" required></textarea>
                </div>
                <div class="grid-2">
                    <div class="form-group"><label>Đáp án A</label><input name="optionA" type="text" class="form-control" required></div>
                    <div class="form-group"><label>Đáp án B</label><input name="optionB" type="text" class="form-control" required></div>
                    <div class="form-group"><label>Đáp án C</label><input name="optionC" type="text" class="form-control" required></div>
                    <div class="form-group"><label>Đáp án D</label><input name="optionD" type="text" class="form-control" required></div>
                </div>
                <div class="form-group">
                    <label>Đáp án đúng</label>
                    <select name="correctOption" class="form-control">
                        <option value="A">A</option>
                        <option value="B">B</option>
                        <option value="C">C</option>
                        <option value="D">D</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Giải thích đáp án</label>
                    <input name="explanation" type="text" class="form-control">
                </div>
                <button type="submit" class="btn btn-primary">Lưu câu hỏi</button>
            </form>
        </section>

        <section class="card">
            <h2 class="section-title" style="font-size:1.15rem; margin-bottom:14px;">Ngân hàng Câu hỏi Quiz (<c:out value="${questions.size()}"/>)</h2>
            <div class="table-wrap" style="max-height:560px; overflow-y:auto;">
                <table>
                    <thead>
                    <tr>
                        <th>Cấp</th>
                        <th>Câu hỏi &amp; Đáp án</th>
                        <th>Xóa</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="q" items="${questions}">
                        <tr>
                            <td><span class="level-pill level-${q.levelCode}"><c:out value="${q.levelCode}"/></span></td>
                            <td>
                                <div style="font-weight:600;"><c:out value="${q.questionText}"/></div>
                                <div style="font-size:0.8rem; color:var(--success);">Đáp án đúng: <strong><c:out value="${q.correctOption}"/></strong></div>
                            </td>
                            <td>
                                <form method="post" action="${pageContext.request.contextPath}/admin" data-confirm="Xóa câu hỏi Quiz này?">
                                    <input type="hidden" name="_csrf" value="<c:out value='${sessionScope.csrfToken}'/>">
                                    <input type="hidden" name="action" value="deleteQuiz">
                                    <input type="hidden" name="id" value="${q.id}">
                                    <button type="submit" class="btn btn-danger btn-xs">Xóa</button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </section>
    </div>
</c:if>

<%@ include file="fragments/footer.jsp" %>
