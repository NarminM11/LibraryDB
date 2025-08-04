USE [Library];
GO

-- 1. Write a function that returns a list of books with the minimum number of pages issued by a particular publisher.
-- 1. Müəyyən Publisher tərəfindən çap olunmuş minimum səhifəli kitabların siyahısını çıxaran funksiya yazın

CREATE FUNCTION MinPageBooksByPress(@PressName NVARCHAR(30))
RETURNS TABLE
AS
RETURN
SELECT bk.Id, bk.Name, bk.Pages
FROM Books bk
JOIN Press prs ON bk.Id_Press = prs.Id
WHERE prs.Name = @PressName
  AND bk.Pages = (
    SELECT MIN(bk2.Pages)
    FROM Books bk2
    WHERE bk2.Id_Press = prs.Id
  );



--------------------------------------------------------------------------------------------------------------------------
-- 2. Write a function that returns the names of publishers who have published books with an average number of pages greater than N. The average number of pages is passed through the parameter.
-- 2. Orta səhifə sayı N-dən çox səhifəli kitab çap edən Publisherlərin adını qaytaran funksiya yazın. N parameter olaraq göndərilir.
CREATE FUNCTION PressesWithAvgPagesGreaterThan(@N INT)
RETURNS TABLE
AS
RETURN
SELECT prs.Id, prs.Name, AVG(CAST(bk.Pages AS DECIMAL(10,2))) AS AvgPages
FROM Books bk
JOIN Press prs ON bk.Id_Press = prs.Id
GROUP BY prs.Id, prs.Name
HAVING AVG(CAST(bk.Pages AS DECIMAL(10,2))) > @N;
--------------------------------------------------------------------------------------------------------------------------
-- 3. Write a function that returns the total sum of the pages of all the books in the library issued by the specified publisher.
-- 3. Müəyyən Publisher tərəfindən çap edilmiş bütün kitab səhifələrinin cəmini tapan və qaytaran funksiya yazın.

CREATE FUNCTION TotalPagesByPress(@PressName NVARCHAR(30))
RETURNS TABLE
AS
RETURN
SELECT prs.Id, prs.Name,
       SUM(bk.Pages * bk.Quantity) AS TotalPages       
FROM Books bk
JOIN Press prs ON bk.Id_Press = prs.Id
WHERE prs.Name = @PressName
GROUP BY prs.Id, prs.Name;

--------------------------------------------------------------------------------------------------------------------------
-- 4. Write a function that returns a list of names and surnames of all students who took books between the two specified dates.
-- 4. Müəyyən iki tarix aralığında kitab götürmüş Studentlərin ad və soyadını list şəklində qaytaran funksiya yazın.
CREATE FUNCTION StudentsWhoTookBooks()
RETURNS TABLE
AS
RETURN
SELECT DISTINCT st.Id, st.FirstName, st.LastName
FROM S_Cards sc
JOIN Students st ON sc.Id_Student = st.Id;
--------------------------------------------------------------------------------------------------------------------------
-- 5. Write a function that returns a list of students who are currently working with the specified book of a certain author.
-- 5. Müəyyən kitabla hal hazırda işləyən bütün tələbələrin siyahısını qaytaran funksiya yazın.
CREATE FUNCTION StudentsWithBookByAuthor(
    @BookName NVARCHAR(100),
    @AuthorLastName NVARCHAR(25)
)
RETURNS TABLE
AS
RETURN
SELECT DISTINCT st.Id, st.FirstName, st.LastName
FROM S_Cards sc
JOIN Books bk ON sc.Id_Book = bk.Id
JOIN Authors ath ON bk.Id_Author = ath.Id
JOIN Students st ON sc.Id_Student = st.Id
WHERE bk.Name = @BookName
  AND ath.LastName = @AuthorLastName
  AND sc.DateIn IS NULL;
--------------------------------------------------------------------------------------------------------------------------
-- 6. Write a function that returns information about publishers whose total number of pages of books issued by them is greater than N.
-- 6. Çap etdiyi bütün səhifə cəmi N-dən böyük olan Publisherlər haqqında informasiya qaytaran funksiya yazın.
CREATE FUNCTION PressesWithTotalIssuedPagesGreaterThan(@N INT)
RETURNS TABLE
AS
RETURN
SELECT prs.Id, prs.Name,
       SUM(bk.Pages * bk.Quantity) AS TotalPages
FROM Books bk
JOIN Press prs ON bk.Id_Press = prs.Id
GROUP BY prs.Id, prs.Name
HAVING SUM(bk.Pages * bk.Quantity) > @N;
--------------------------------------------------------------------------------------------------------------------------
-- 7. Write a function that returns information about the most popular author among students and about the number of books of this author taken in the library.
-- 7.Studentlər arasında Ən popular avtor və onun götürülmüş kitablarının sayı haqqında informasiya verən funksiya yazın 
CREATE FUNCTION MostPopularAuthorByStudents()
RETURNS TABLE
AS
RETURN
SELECT TOP (1) 
       ath.Id, ath.FirstName, ath.LastName,
       COUNT(*) AS BorrowCount
FROM S_Cards sc
JOIN Books bk ON sc.Id_Book = bk.Id
JOIN Authors ath ON bk.Id_Author = ath.Id
GROUP BY ath.Id, ath.FirstName, ath.LastName
ORDER BY COUNT(*) DESC;
--------------------------------------------------------------------------------------------------------------------------
-- 8. Write a function that returns a list of books that were taken by both teachers and students.
-- Studentlər və Teacherlər (hər ikisi) tərəfindən götürülmüş (ortaq - həm onlar həm bunlar) kitabların listini qaytaran funksiya yazın.
CREATE FUNCTION BooksTakenByStudentsAndTeachers()
RETURNS TABLE
AS
RETURN
SELECT bk.Id, bk.Name
FROM Books bk
WHERE EXISTS (
    SELECT 1 FROM S_Cards sc WHERE sc.Id_Book = bk.Id
)
  AND EXISTS (
    SELECT 1 FROM T_Cards tc WHERE tc.Id_Book = bk.Id
);
--------------------------------------------------------------------------------------------------------------------------
-- 9. Write a function that returns the number of students who did not take books.
-- 9. Kitab götürməyən tələbələrin sayını qaytaran funksiya yazın.
CREATE FUNCTION CountStudentsWithNoBooks2()
RETURNS INT
AS
BEGIN
    RETURN (
      SELECT COUNT(*)
      FROM Students st
      WHERE NOT EXISTS (
        SELECT 1 FROM S_Cards sc
        WHERE sc.Id_Student = st.Id
      )
    );
END;
--------------------------------------------------------------------------------------------------------------------------
-- 10. Write a function that returns a list of librarians and the number of books issued by each of them.
-- 10. Kitabxanaçılar və onların verdiyi kitabların sayını qaytaran funksiya yazın.
CREATE FUNCTION LibrarianIssueCounts()
RETURNS TABLE
AS
RETURN
SELECT lb.Id, lb.FirstName, lb.LastName,
       COUNT(*) AS IssueCount
FROM dbo.S_Cards sc
JOIN dbo.Libs lb ON sc.Id_Lib = lb.Id
GROUP BY lb.Id, lb.FirstName, lb.LastName;



SELECT * FROM MinPageBooksByPress('BHV');
SELECT * FROM PressesWithAvgPagesGreaterThan(400);
SELECT * FROM TotalPagesByPress('Binom');
SELECT * FROM StudentsWhoTookBooks();
SELECT * FROM StudentsWithBookByAuthor('Visual Basic 6', 'Carpov');
SELECT * FROM PressesWithTotalIssuedPagesGreaterThan(1000);
SELECT * FROM MostPopularAuthorByStudents();
SELECT * FROM BooksTakenByStudentsAndTeachers();
SELECT dbo.CountStudentsWithNoBooks2();
SELECT * FROM LibrarianIssueCounts();
