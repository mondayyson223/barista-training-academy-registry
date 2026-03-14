;; title: barista_training_academy_registry
;; version: 1.0.0
;; summary: Smart contract for Barista Training Academy Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u403)
(define-constant ERR-ALREADY-EXISTS u409)
(define-constant ERR-INVALID-INPUT u400)

(define-data-var academy-counter uint u0)
(define-data-var instructor-counter uint u0)

(define-map academies
  { academy-id: uint }
  {
    name: (string-ascii 100),
    owner: principal,
    location: (string-ascii 100),
    created-at: uint,
    active: bool
  }
)

(define-map instructors
  { instructor-id: uint }
  {
    name: (string-ascii 100),
    academy-id: uint,
    certifications: uint,
    registered-at: uint,
    active: bool
  }
)

(define-map academy-courses
  { academy-id: uint, course-id: uint }
  {
    name: (string-ascii 100),
    level: (string-ascii 20),
    duration-hours: uint,
    max-students: uint
  }
)

(define-map enrollments
  { instructor-id: uint, course-id: uint }
  {
    enrolled-at: uint,
    completed: bool,
    completion-date: (optional uint)
  }
)

(define-public (register-academy (name (string-ascii 100)) (location (string-ascii 100)))
  (let
    (
      (academy-id (+ (var-get academy-counter) u1))
    )
    (if (> (len name) u0)
      (begin
        (map-set academies
          { academy-id: academy-id }
          {
            name: name,
            owner: tx-sender,
            location: location,
            created-at: burn-block-height,
            active: true
          }
        )
        (var-set academy-counter academy-id)
        (ok academy-id)
      )
      (err ERR-INVALID-INPUT)
    )
  )
)

(define-public (register-instructor (name (string-ascii 100)) (academy-id uint) (certifications uint))
  (let
    (
      (academy (map-get? academies { academy-id: academy-id }))
      (instructor-id (+ (var-get instructor-counter) u1))
    )
    (if (is-some academy)
      (begin
        (map-set instructors
          { instructor-id: instructor-id }
          {
            name: name,
            academy-id: academy-id,
            certifications: certifications,
            registered-at: burn-block-height,
            active: true
          }
        )
        (var-set instructor-counter instructor-id)
        (ok instructor-id)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (add-course (academy-id uint) (course-id uint) (name (string-ascii 100)) (level (string-ascii 20)) (duration-hours uint) (max-students uint))
  (let
    (
      (academy (map-get? academies { academy-id: academy-id }))
    )
    (if (is-some academy)
      (begin
        (map-set academy-courses
          { academy-id: academy-id, course-id: course-id }
          {
            name: name,
            level: level,
            duration-hours: duration-hours,
            max-students: max-students
          }
        )
        (ok true)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (enroll-instructor (instructor-id uint) (course-id uint))
  (let
    (
      (instructor (map-get? instructors { instructor-id: instructor-id }))
    )
    (if (is-some instructor)
      (begin
        (map-set enrollments
          { instructor-id: instructor-id, course-id: course-id }
          {
            enrolled-at: burn-block-height,
            completed: false,
            completion-date: none
          }
        )
        (ok true)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (complete-course (instructor-id uint) (course-id uint))
  (let
    (
      (enrollment (map-get? enrollments { instructor-id: instructor-id, course-id: course-id }))
    )
    (match enrollment
      enrollment-data
      (begin
        (map-set enrollments
          { instructor-id: instructor-id, course-id: course-id }
          {
            enrolled-at: (get enrolled-at enrollment-data),
            completed: true,
            completion-date: (some burn-block-height)
          }
        )
        (ok true)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-read-only (get-academy (academy-id uint))
  (map-get? academies { academy-id: academy-id })
)

(define-read-only (get-instructor (instructor-id uint))
  (map-get? instructors { instructor-id: instructor-id })
)

(define-read-only (get-enrollment-status (instructor-id uint) (course-id uint))
  (map-get? enrollments { instructor-id: instructor-id, course-id: course-id })
)
