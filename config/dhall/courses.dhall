-- courses.dhall

{-
  This file holds the semester courses of this repository.

  If you are an author contributing to this project, add a new course the following way:
  ```
    let course-ref
        : T.Course
        = { title = "The course title"
          , subtitle = "The course subtitle"
          , abstract =
              ''
              The abstract of your course
              ''
          , authors = [ A.buzzy ]
          , content = [ L.s01l01 ]
          }
  ```
  and add your course to `adsCourses`:
  ```
    let adsCourses
        : List T.CourseMap
        = [ { mapKey = "course-ref", mapValue = course-ref } ]
  ```

  If you are not sure about how to fill this file for your course, ask for help in your PR.
-}
let T = ./types.dhall

let L = ./lectures.dhall

let A = ./authors.dhall

let a-ds-s1
    : T.Course
    = { title = "Algorithms and Data Structures"
      , subtitle = "Lecture notes — Semester 1"
      , abstract =
          ''
          This semester is about core concepts of algorithms:
          You will learn about simple data structures, algorithms and also techniques to analyse them.
          The concepts you will learn this semester will be used multiple times across the next ones.
          ''
      , authors = [ A.buzzy ]
      , content =
        [ L.s01l01
        , L.s01l02
        , L.s01l03
        , L.s01l04
        , L.s01l05
        , L.s01l06
        , L.s01l07
        , L.s01l08
        , L.s01l09
        , L.s01l10
        , L.s01l11
        , L.s01l12
        , L.s01l13
        , L.s01l14
        , L.s01l15
        ]
      }

let a-ds-s2
    : T.Course
    = { title = "Algorithms and Data Structures"
      , subtitle = "Lecture notes — Semester 2"
      , abstract =
          ''
          In this semester, we continue to explore core concepts:
          We will begin with trees, a lot of tree types to do many things,
          after that we will talk about when an algorithm needs external memory
          and finally a chapter on complexity classes.
          ''
      , authors = [ A.buzzy ]
      , content = [ L.s02l01 ]
      }

let adsCourses
    : List T.CourseMap
    = [ { mapKey = "a-ds-s1", mapValue = a-ds-s1 }
      , { mapKey = "a-ds-s2", mapValue = a-ds-s2 }
      ]

in  adsCourses
