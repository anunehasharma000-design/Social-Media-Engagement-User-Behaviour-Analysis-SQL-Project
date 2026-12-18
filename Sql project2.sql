--Objective question1--
SELECT * 
FROM users
WHERE username IS NULL;

To check duplicate values:

SELECT user_id, photo_id, COUNT(*)
FROM likes
GROUP BY user_id, photo_id
HAVING COUNT(*) > 1;

--Q2--
SELECT 
    u.id,
    u.username,
    COUNT(DISTINCT p.id) AS total_posts,
    COUNT(DISTINCT l.photo_id) AS total_likes,
    COUNT(DISTINCT c.id) AS total_comments
FROM users u
LEFT JOIN photos p ON u.id = p.user_id
LEFT JOIN likes l ON u.id = l.user_id
LEFT JOIN comments c ON u.id = c.user_id
GROUP BY u.id, u.username;

SELECT 
    user_id,
    CASE 
        WHEN total_activity = 0 THEN 'Inactive'
        WHEN total_activity BETWEEN 1 AND 5 THEN 'Low Activity'
        WHEN total_activity BETWEEN 6 AND 15 THEN 'Medium Activity'
        ELSE 'High Activity'
    END AS activity_level
FROM (
    SELECT 
        u.id AS user_id,
        COUNT(DISTINCT p.id) +
        COUNT(DISTINCT l.photo_id) +
        COUNT(DISTINCT c.id) AS total_activity
    FROM users u
    LEFT JOIN photos p ON u.id = p.user_id
    LEFT JOIN likes l ON u.id = l.user_id
    LEFT JOIN comments c ON u.id = c.user_id
    GROUP BY u.id
) t;


---Q3--

SELECT 
    AVG(tag_count) AS avg_tags_per_post
FROM (
    SELECT 
        p.id,
        COUNT(pt.tag_id) AS tag_count
    FROM photos p
    LEFT JOIN photo_tags pt ON p.id = pt.photo_id
    GROUP BY p.id
) t;

--Q4--
SELECT 
    u.id,
    u.username,
    COUNT(DISTINCT p.id) AS total_posts,
    COUNT(DISTINCT l.user_id) AS total_likes,
    COUNT(DISTINCT c.id) AS total_comments,
    (COUNT(DISTINCT l.user_id) + COUNT(DISTINCT c.id)) AS total_engagement,
    ROUND(
        (COUNT(DISTINCT l.user_id) + COUNT(DISTINCT c.id)) 
        / COUNT(DISTINCT p.id), 2
    ) AS engagement_rate,
    RANK() OVER (
        ORDER BY 
        (COUNT(DISTINCT l.user_id) + COUNT(DISTINCT c.id)) 
        / COUNT(DISTINCT p.id) DESC
    ) AS engagement_rank
FROM users u
JOIN photos p ON u.id = p.user_id
LEFT JOIN likes l ON p.id = l.photo_id
LEFT JOIN comments c ON p.id = c.photo_id
GROUP BY u.id, u.username
HAVING COUNT(DISTINCT p.id) > 0
ORDER BY engagement_rank
LIMIT 10;


--Q5--
SELECT 
    u.id,
    u.username,
    COUNT(DISTINCT f1.follower_id) AS total_followers,
    COUNT(DISTINCT f2.followee_id) AS total_following
FROM users u
LEFT JOIN follows f1 
    ON u.id = f1.followee_id   
LEFT JOIN follows f2 
    ON u.id = f2.follower_id  
GROUP BY u.id, u.username
ORDER BY total_followers DESC, total_following DESC;

--Q6--

SELECT 
    u.id,
    u.username,

    COUNT(DISTINCT p.id) AS total_posts,
    COUNT(DISTINCT l.user_id) AS total_likes,
    COUNT(DISTINCT c.id) AS total_comments,

    (COUNT(DISTINCT l.user_id) + COUNT(DISTINCT c.id)) AS total_engagement,

    ROUND(
        (COUNT(DISTINCT l.user_id) + COUNT(DISTINCT c.id)) 
        / COUNT(DISTINCT p.id), 2
    ) AS avg_engagement_rate

FROM users u
JOIN photos p ON u.id = p.user_id
LEFT JOIN likes l ON p.id = l.photo_id
LEFT JOIN comments c ON p.id = c.photo_id

GROUP BY u.id, u.username
HAVING COUNT(DISTINCT p.id) > 0
ORDER BY avg_engagement_rate DESC
LIMIT 10;

--Q7--
SELECT 
    u.id,
    u.username
FROM users u
LEFT JOIN likes l 
    ON u.id = l.user_id
WHERE l.user_id IS NULL;

--Q8--

SELECT 
    t.tag_name,

    COUNT(DISTINCT p.id) AS total_posts,
    COUNT(l.user_id) AS total_likes,
    COUNT(c.id) AS total_comments,

    (COUNT(l.user_id) + COUNT(c.id)) AS total_engagement,

    ROUND(
        (COUNT(l.user_id) + COUNT(c.id)) / COUNT(DISTINCT p.id), 
        2
    ) AS avg_engagement

FROM tags t
JOIN photo_tags pt ON t.id = pt.tag_id
JOIN photos p ON pt.photo_id = p.id
LEFT JOIN likes l ON p.id = l.photo_id
LEFT JOIN comments c ON p.id = c.photo_id

GROUP BY t.tag_name
ORDER BY avg_engagement DESC;

--Q9--

SELECT 
    t.tag_name,

    COUNT(DISTINCT p.id) AS total_posts,
    COUNT(DISTINCT l.user_id) AS total_likes,
    COUNT(DISTINCT c.id) AS total_comments,

    (COUNT(DISTINCT l.user_id) + COUNT(DISTINCT c.id)) AS total_engagement

FROM tags t
JOIN photo_tags pt ON t.id = pt.tag_id
JOIN photos p ON pt.photo_id = p.id
LEFT JOIN likes l ON p.id = l.photo_id
LEFT JOIN comments c ON p.id = c.photo_id

GROUP BY t.tag_name
ORDER BY total_engagement DESC;

--Q10--

SELECT 
    u.id,
    u.username,

    COALESCE(l.total_likes, 0) AS total_likes,
    COALESCE(c.total_comments, 0) AS total_comments,
    COALESCE(pt.total_photo_tags, 0) AS total_photo_tags

FROM users u

LEFT JOIN (
    SELECT 
        p.user_id,
        COUNT(l.id) AS total_likes
    FROM photos p
    LEFT JOIN likes l ON p.id = l.photo_id
    GROUP BY p.user_id
) l ON u.id = l.user_id

LEFT JOIN (
    SELECT 
        p.user_id,
        COUNT(c.id) AS total_comments
    FROM photos p
    LEFT JOIN comments c ON p.id = c.photo_id
    GROUP BY p.user_id
) c ON u.id = c.user_id

LEFT JOIN (
    SELECT 
        p.user_id,
        COUNT(pt.tag_id) AS total_photo_tags
    FROM photos p
    LEFT JOIN photo_tags pt ON p.id = pt.photo_id
    GROUP BY p.user_id
) pt ON u.id = pt.user_id

ORDER BY total_likes DESC;

--Q11--
WITH MonthlyEngagement AS (
    SELECT 
        u.id AS user_id,
        u.username,

        COALESCE(l.total_likes, 0) AS total_likes,
        COALESCE(c.total_comments, 0) AS total_comments,

        (COALESCE(l.total_likes, 0) + COALESCE(c.total_comments, 0)) AS total_engagement

    FROM users u

    LEFT JOIN (
        SELECT user_id, COUNT(photo_id) AS total_likes
        FROM likes
        GROUP BY user_id
    ) l ON u.id = l.user_id

    LEFT JOIN (
        SELECT user_id, COUNT(id) AS total_comments
        FROM comments
        GROUP BY user_id
    ) c ON u.id = c.user_id
)

SELECT 
    user_id,
    username,
    total_likes,
    total_comments,
    total_engagement,
    RANK() OVER (ORDER BY total_engagement DESC) AS engagement_rank
FROM MonthlyEngagement
ORDER BY engagement_rank;

--Q12--

WITH PhotoLikes AS (
    SELECT 
        p.id AS photo_id,
        COUNT(l.user_id) AS total_likes
    FROM photos p
    LEFT JOIN likes l ON p.id = l.photo_id
    GROUP BY p.id
),

HashtagAvgLikes AS (
    SELECT 
        t.tag_name,
        AVG(pl.total_likes) AS avg_likes
    FROM tags t
    JOIN photo_tags pt ON t.id = pt.tag_id
    JOIN PhotoLikes pl ON pt.photo_id = pl.photo_id
    GROUP BY t.tag_name
)

SELECT 
    tag_name,
    ROUND(avg_likes, 4) AS avg_likes
FROM HashtagAvgLikes
ORDER BY avg_likes DESC;

--Q13--

SELECT 
    f1.follower_id AS user_id,
    f1.followee_id AS followed_user
FROM follows f1
JOIN follows f2 
    ON f1.follower_id = f2.followee_id
   AND f1.followee_id = f2.follower_id
WHERE f1.created_at > f2.created_at;

----Subjective Question-----

--Q1--
WITH TotalLikes AS (
    SELECT user_id, COUNT(*) AS total_likes
    FROM likes
    GROUP BY user_id
),
TotalComments AS (
    SELECT user_id, COUNT(*) AS total_comments
    FROM comments
    GROUP BY user_id
),
PhotosPosted AS (
    SELECT user_id, COUNT(*) AS total_posts
    FROM photos
    GROUP BY user_id
),
Followers AS (
    SELECT followee_id AS user_id, COUNT(*) AS total_followers
    FROM follows
    GROUP BY followee_id
)
SELECT 
    u.id,
    u.username,
    COALESCE(tl.total_likes,0) AS total_likes,
    COALESCE(tc.total_comments,0) AS total_comments,
    COALESCE(pp.total_posts,0) AS total_posts,
    COALESCE(f.total_followers,0) AS total_followers,
    (COALESCE(tl.total_likes,0) + 
     COALESCE(tc.total_comments,0)) AS total_engagement
FROM users u
LEFT JOIN TotalLikes tl ON u.id = tl.user_id
LEFT JOIN TotalComments tc ON u.id = tc.user_id
LEFT JOIN PhotosPosted pp ON u.id = pp.user_id
LEFT JOIN Followers f ON u.id = f.user_id
ORDER BY total_engagement DESC, total_followers DESC;

--Q2--
SELECT
    u.id,
    u.username,
    COUNT(DISTINCT p.id) AS total_posts,
    COUNT(DISTINCT l.user_id) AS total_likes,
    COUNT(DISTINCT c.id) AS total_comments
FROM users u
LEFT JOIN photos p
    ON u.id = p.user_id
LEFT JOIN likes l
    ON u.id = l.user_id
LEFT JOIN comments c
    ON u.id = c.user_id
GROUP BY u.id, u.username
HAVING total_posts = 0
   AND total_likes = 0
   AND total_comments = 0;

--Q3--
WITH PhotoEngagement AS (
    SELECT 
        p.id AS photo_id,
        COUNT(DISTINCT l.user_id) AS total_likes,
        COUNT(DISTINCT c.id) AS total_comments,
        (COUNT(DISTINCT l.user_id) + COUNT(DISTINCT c.id)) AS total_engagement
    FROM photos p
    LEFT JOIN likes l ON p.id = l.photo_id
    LEFT JOIN comments c ON p.id = c.photo_id
    GROUP BY p.id
),

HashtagEngagement AS (
    SELECT 
        t.tag_name,
        COUNT(DISTINCT pt.photo_id) AS total_posts,
        SUM(pe.total_likes) AS total_likes,
        SUM(pe.total_comments) AS total_comments,
        ROUND(
            SUM(pe.total_engagement) / COUNT(DISTINCT pt.photo_id), 
            2
        ) AS avg_engagement
    FROM tags t
    JOIN photo_tags pt ON t.id = pt.tag_id
    JOIN PhotoEngagement pe ON pt.photo_id = pe.photo_id
    GROUP BY t.tag_name
)

SELECT *
FROM HashtagEngagement
ORDER BY avg_engagement DESC
LIMIT 10;


-Q4--

WITH EngagementByTime AS (
    SELECT 
        HOUR(p.created_at) AS post_hour,

        COUNT(DISTINCT p.id) AS total_posts,
        COUNT(DISTINCT l.user_id) AS total_likes,
        COUNT(DISTINCT c.id) AS total_comments,

        (COUNT(DISTINCT l.user_id) + COUNT(DISTINCT c.id)) AS total_engagement
    FROM photos p
    LEFT JOIN likes l ON p.id = l.photo_id
    LEFT JOIN comments c ON p.id = c.photo_id
    GROUP BY HOUR(p.created_at)
)

SELECT 
    post_hour,
    total_posts,
    total_likes,
    total_comments,
    total_engagement,
    ROUND(total_engagement / total_posts, 2) AS avg_engagement
FROM EngagementByTime
ORDER BY avg_engagement DESC;


--Q5--

WITH UserStats AS (
    SELECT 
        u.id AS user_id,
        u.username,

        COUNT(DISTINCT p.id) AS total_posts,
        COUNT(DISTINCT l.user_id) AS total_likes,
        COUNT(DISTINCT c.id) AS total_comments,

        (COUNT(DISTINCT l.user_id) + COUNT(DISTINCT c.id)) AS total_engagement,

        ROUND(
            (COUNT(DISTINCT l.user_id) + COUNT(DISTINCT c.id)) 
            / COUNT(DISTINCT p.id), 2
        ) AS engagement_rate

    FROM users u
    LEFT JOIN photos p ON u.id = p.user_id
    LEFT JOIN likes l ON p.id = l.photo_id
    LEFT JOIN comments c ON p.id = c.photo_id
    GROUP BY u.id, u.username
),

Followers AS (
    SELECT 
        followee_id AS user_id,
        COUNT(follower_id) AS total_followers
    FROM follows
    GROUP BY followee_id
)

SELECT 
    us.user_id,
    us.username,
    f.total_followers,
    us.total_engagement,
    us.engagement_rate,

    RANK() OVER (
        ORDER BY f.total_followers DESC, us.engagement_rate DESC
    ) AS influencer_rank

FROM UserStats us
LEFT JOIN Followers f ON us.user_id = f.user_id

WHERE us.total_posts > 0
ORDER BY influencer_rank
LIMIT 10;

--Q6--

WITH UserActivity AS (
    SELECT 
        u.id AS user_id,
        u.username,

        COUNT(DISTINCT p.id) AS total_posts,
        COUNT(DISTINCT l.user_id) AS total_likes,
        COUNT(DISTINCT c.id) AS total_comments,

        (COUNT(DISTINCT p.id) +
         COUNT(DISTINCT l.user_id) +
         COUNT(DISTINCT c.id)) AS engagement_score

    FROM users u
    LEFT JOIN photos p ON u.id = p.user_id
    LEFT JOIN likes l ON p.id = l.photo_id
    LEFT JOIN comments c ON p.id = c.photo_id
    GROUP BY u.id, u.username
)

SELECT 
    user_id,
    username,
    total_posts,
    total_likes,
    total_comments,
    engagement_score,

    CASE 
        WHEN engagement_score = 0 THEN 'Inactive'
        WHEN engagement_score BETWEEN 1 AND 50 THEN 'Low Activity'
        WHEN engagement_score BETWEEN 51 AND 150 THEN 'Moderate Activity'
        ELSE 'Highly Active'
    END AS user_segment

FROM UserActivity
ORDER BY engagement_score DESC;


-Q7--

SELECT 
    campaign_id,

    SUM(impressions) AS total_impressions,
    SUM(clicks) AS total_clicks,
    SUM(conversions) AS total_conversions,

    ROUND(SUM(clicks) / SUM(impressions) * 100, 2) AS CTR,          
    ROUND(SUM(conversions) / SUM(clicks) * 100, 2) AS conversion_rate,
    ROUND(SUM(conversions) / SUM(impressions) * 100, 2) AS overall_rate

FROM ad_campaigns
GROUP BY campaign_id
ORDER BY conversion_rate DESC;

--Q8--

WITH UserActivity AS (
    SELECT 
        u.id AS user_id,
        u.username,

        COUNT(DISTINCT p.id) AS total_posts,
        COUNT(DISTINCT l.user_id) AS total_likes_received,
        COUNT(DISTINCT c.id) AS total_comments_received,

        (COUNT(DISTINCT l.user_id) + COUNT(DISTINCT c.id)) AS total_engagement,

        ROUND(
            (COUNT(DISTINCT l.user_id) + COUNT(DISTINCT c.id)) 
            / COUNT(DISTINCT p.id), 2
        ) AS engagement_rate

    FROM users u
    LEFT JOIN photos p ON u.id = p.user_id
    LEFT JOIN likes l ON p.id = l.photo_id
    LEFT JOIN comments c ON p.id = c.photo_id

    GROUP BY u.id, u.username
),

Followers AS (
    SELECT 
        followee_id AS user_id,
        COUNT(follower_id) AS total_followers
    FROM follows
    GROUP BY followee_id
)

SELECT 
    ua.user_id,
    ua.username,
    f.total_followers,
    ua.total_posts,
    ua.total_engagement,
    ua.engagement_rate,

    RANK() OVER (
        ORDER BY ua.engagement_rate DESC, f.total_followers DESC
    ) AS ambassador_rank

FROM UserActivity ua
LEFT JOIN Followers f ON ua.user_id = f.user_id

WHERE ua.total_posts > 0
ORDER BY ambassador_rank
LIMIT 10;

---Q10---
SET SQL_SAFE_UPDATES = 0;

UPDATE User_Interactions
SET Engagement_Type = 'Heart'
WHERE Engagement_Type = 'Like';









