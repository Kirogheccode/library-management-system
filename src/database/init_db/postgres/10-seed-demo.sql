-- Fictional data for local catalog, inventory, and room-booking workflows.
BEGIN;

INSERT INTO public.branches (branch_id, name, name_short, address, contact)
VALUES
    (1, 'North Campus Library', 'North', 'North Campus, Demo University', 'north@example.invalid'),
    (2, 'South Campus Library', 'South', 'South Campus, Demo University', 'south@example.invalid');

ALTER SEQUENCE public.branches_branch_id_seq RESTART WITH 3;

INSERT INTO public.books (book_id, title, author, description, genres, language_code, book_format, num_pages, rating, price)
VALUES
    ('demo-book-1', 'The Quiet Compiler', ARRAY['Morgan Reed'], 'A guide to compilers, parsing, and code generation.', ARRAY['Computer Science'], 'English', 'Paperback', 224, 4.3, 18.00),
    ('demo-book-2', 'Networks on Paper', ARRAY['Avery Chen'], 'Diagrams and exercises for learning computer networking.', ARRAY['Computer Science'], 'English', 'Paperback', 196, 4.2, 16.00),
    ('demo-book-3', 'Rows and Relations', ARRAY['Sam Parker'], 'An introduction to queries, relational design, and transactions.', ARRAY['Databases'], 'English', 'Paperback', 280, 4.6, 24.00),
    ('demo-book-4', 'Making Sense of Logs', ARRAY['Jamie Quinn'], 'A set of exercises for tracing failures in software systems.', ARRAY['Computer Science'], 'English', 'Paperback', 210, 4.1, 19.00),
    ('demo-book-5', 'Working with Graphs', ARRAY['Riley Stone'], 'Algorithms for paths, networks, and connected data.', ARRAY['Mathematics'], 'English', 'Hardcover', 252, 4.4, 25.00),
    ('demo-book-6', 'The Small Observatory', ARRAY['Casey Lane'], 'Field notes for a first year of observing the night sky.', ARRAY['Science'], 'English', 'Paperback', 184, 4.0, 15.00),
    ('demo-book-7', 'Experiments in Everyday Physics', ARRAY['Taylor Brooks'], 'Experiments you can repeat with materials found at home.', ARRAY['Science'], 'English', 'Paperback', 176, 4.2, 16.00),
    ('demo-book-8', 'Thinking in Probabilities', ARRAY['Jordan Lee'], 'Worked examples covering uncertainty and statistical inference.', ARRAY['Mathematics'], 'English', 'Hardcover', 304, 4.5, 29.00),
    ('demo-book-9', 'Maps of Imaginary Cities', ARRAY['Alex Rivers'], 'A collection of maps and stories about fictional cities.', ARRAY['Fiction'], 'English', 'Hardcover', 168, 4.1, 22.00),
    ('demo-book-10', 'The Lantern Archive', ARRAY['Blair Finch'], 'A mystery about a librarian and a set of missing field notes.', ARRAY['Fiction'], 'English', 'Paperback', 248, 4.4, 17.00),
    ('demo-book-11', 'A Notebook for Field Studies', ARRAY['Robin Hayes'], 'Methods for recording and organizing field observations.', ARRAY['Science'], 'English', 'Paperback', 144, 3.9, 14.00),
    ('demo-book-12', 'Readable Programs', ARRAY['Drew Ellis'], 'Examples of naming, testing, and refactoring small programs.', ARRAY['Computer Science'], 'English', 'Paperback', 232, 4.5, 21.00),
    ('demo-book-13', 'Lập trình qua ví dụ', ARRAY['An Minh'], 'Các bài tập về hàm, mảng và xử lý dữ liệu.', ARRAY['Computer Science'], 'Vietnamese', 'Paperback', 208, 4.2, 16.00),
    ('demo-book-14', 'Thực hành phân tích dữ liệu', ARRAY['Linh Sơn'], 'Các bài tập về đọc bảng số liệu và trình bày kết quả.', ARRAY['Databases'], 'Vietnamese', 'Paperback', 218, 4.3, 18.00),
    ('demo-book-15', 'The Library After Rain', ARRAY['Cameron Bell'], 'Short stories set in and around a campus library.', ARRAY['Fiction'], 'English', 'Paperback', 192, 4.0, 15.00),
    ('demo-book-16', 'Numbers in the Wild', ARRAY['Sasha Grey'], 'Applications of elementary mathematics in everyday settings.', ARRAY['Mathematics'], 'English', 'Paperback', 240, 4.3, 20.00);

INSERT INTO public.library (book_id, branch_id, quantity, available_quantity, shelf)
SELECT books.book_id, branches.branch_id, stock.copies, stock.copies, stock.shelf
FROM public.books
CROSS JOIN public.branches
JOIN (VALUES (1, 3, 'A1'), (2, 2, 'B1')) AS stock(branch_id, copies, shelf)
    ON stock.branch_id = branches.branch_id;

INSERT INTO public.study_room (branch_id, room_name, capacity, description, tv_num, board_num, socket_num, projector_num)
VALUES
    (1, 'North Study Room', 6, 'Small group study room.', 0, 1, 4, 0),
    (2, 'South Study Room', 8, 'Group study room with a projector.', 0, 1, 6, 1);

INSERT INTO public.room_avail (room_id, start_time, end_time)
SELECT rooms.room_id, slots.start_time, slots.end_time
FROM public.study_room AS rooms
CROSS JOIN (
    VALUES
        (TIME '08:00', TIME '10:00'),
        (TIME '10:00', TIME '12:00'),
        (TIME '13:00', TIME '15:00')
) AS slots(start_time, end_time);

COMMIT;
