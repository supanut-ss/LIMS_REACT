/* mst.v_mst_user_location_scope - data scope of a user (BR-14).
   A user mapped to a location (mst.t_mst_user_location) may see/act on that location and every active location
   below it (warehouse -> building -> line / area -> point). One row per (user_id, location_id);
   scope_location_id is the mapped location the row comes from (the nearest one when several apply).
   Queue SPs / the API filter with: location_id IN (SELECT location_id FROM mst.v_mst_user_location_scope WHERE user_id = @user). */
CREATE OR ALTER VIEW mst.v_mst_user_location_scope
AS
WITH tree AS (
    SELECT  ul.user_id, l.location_id, l.location_id AS scope_location_id, 0 AS depth
    FROM mst.t_mst_user_location ul
    JOIN mst.t_mst_location l ON l.location_id = ul.location_id AND l.is_active = 1
    UNION ALL
    SELECT  t.user_id, c.location_id, t.scope_location_id, t.depth + 1
    FROM tree t
    JOIN mst.t_mst_location c ON c.parent_location_id = t.location_id AND c.is_active = 1
    WHERE t.depth < 10                                  -- guard against a cycle in parent_location_id
), ranked AS (
    SELECT user_id, location_id, scope_location_id,
           ROW_NUMBER() OVER (PARTITION BY user_id, location_id ORDER BY depth, scope_location_id) AS rn
    FROM tree
)
SELECT  r.user_id,
        r.location_id,
        l.location_type,
        l.location_code,
        l.location_name,
        l.flow_code,
        l.parent_location_id,
        r.scope_location_id
FROM ranked r
JOIN mst.t_mst_location l ON l.location_id = r.location_id
WHERE r.rn = 1;
GO
