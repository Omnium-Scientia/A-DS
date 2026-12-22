-- types.dhall

{-
    This file holds the types for our configuration.
-}
let Author
    : Type
    = { name : Text, contact : Optional Text, organisation : Optional Text }

let Lecture
    : Type
    = { file : Text
      , chapter : Natural
      , title : Text
      , subtitle : Optional Text
      , abstract : Optional Text
      }

let Course
    : Type
    = { title : Text
      , subtitle : Text
      , abstract : Text
      , authors : List Author
      , content : List Lecture
      }

let CourseMap
    : Type
    = { mapKey : Text, mapValue : Course }

in  { Author, Lecture, Course, CourseMap }
