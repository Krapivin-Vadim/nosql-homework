-- TODO: Implementation

CREATE KEYSPACE homework;

USE homework;

CREATE TABLE users_posts(
    user_id INT,
    post_id INT,
    topic_id INT,
    username TEXT,
    email TEXT,
    content TEXT,
    created_at TIMESTAMP,
    PRIMARY KEY (user_id, created_at)
) WITH CLUSTERING ORDER BY (created_at desc);

SELECT post_id, content, created_at
FROM users_posts
WHERE user_id = 1;

SELECT post_id, content, created_at, username
FROM users_posts
WHERE user_id = 2
LIMIT 1;

SELECT post_id, content, created_at
FROM users_posts
WHERE user_id = 3 and created_at > '2026-03-17 20:50:00.000+0000';

 -- Вариант с 1-ой таблицей

SELECT user_id, username, post_id, created_at
FROM users_posts
WHERE topic_id = 1 and created_at >= '2026-03-17 00:00:00.000+0000' and created_at <= '2026-03-17 23:59:59.999+0000'
ALLOW FILTERING;

 -- Вариант с доп. таблицей

 CREATE TABLE topics_posts(
     topic_id INT,
     post_id INT,
     user_id INT,
     username TEXT,
     email TEXT,
     content TEXT,
     created_at TIMESTAMP,
     PRIMARY KEY (topic_id, created_at)
 ) WITH CLUSTERING ORDER BY (created_at desc);

SELECT user_id, username, post_id, created_at
FROM topics_posts
WHERE topic_id = 1 and created_at >= '2026-03-17 00:00:00.000+0000' and created_at <= '2026-03-17 23:59:59.999+0000';