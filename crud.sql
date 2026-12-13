-- Testing ke liye ek dummy host add karna hai   CREATE(C)
INSERT INTO hosts (
    host_id, host_name,
    host_is_superhost, host_identity_verified
)
VALUES (-1, 'Test Host', 0, 0);

-- Jo host add kiya hai uska data dekhna hai     READ(R)
SELECT *
FROM hosts
WHERE host_id = -1;

-- Host ka naam aur verification status badalna hai   UPDATE(U)
UPDATE hosts
SET host_name = 'Updated Host',
    host_identity_verified = 1
WHERE host_id = -1;

-- Testing wala host hatana hai   DELETE(D)
DELETE FROM hosts
WHERE host_id = -1;