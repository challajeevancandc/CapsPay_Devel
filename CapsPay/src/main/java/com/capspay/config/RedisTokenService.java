package com.capspay.config;

import java.util.UUID;
import java.util.concurrent.TimeUnit;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.security.UserDto;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;

@Service
public class RedisTokenService {

    private static final String TOKEN_PREFIX = "AUTH:TOKEN:";
    private static final long TOKEN_TTL_MINUTES = 60;

    private static final long REFRESH_INTERVAL_MS = 5 * 60 * 1000;

    @Autowired
    private RedisTemplate<String, Object> jsonRedisTemplate;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    CommonDao commonDao;

    public String generateToken(UserDto userDto) {
        String token = UUID.randomUUID().toString();
        String key = TOKEN_PREFIX + token;

        jsonRedisTemplate.opsForValue().set(
                key,
                userDto,
                TOKEN_TTL_MINUTES,
                TimeUnit.MINUTES
        );
        return token;
    }

    public void storeToken(String token, UserDto userDto) {
        jsonRedisTemplate.opsForValue().set(
                TOKEN_PREFIX + token,
                userDto,
                TOKEN_TTL_MINUTES,
                TimeUnit.MINUTES
        );
    }

    public UserDto validateToken(String token) {
        commonDao.saveAPILog("validateToken", "Validating token: " + token , "Redis key: "  + TOKEN_PREFIX + token, "");
        Object value = jsonRedisTemplate.opsForValue()
                .get(TOKEN_PREFIX + token);

        if (value == null) {
            return null;
        }

        // Convert LinkedHashMap → UserDto
        return objectMapper.convertValue(value, UserDto.class);
    }

    public void refreshTokenIfNeeded(String token) {
        String key = TOKEN_PREFIX + token;

        Long ttl = jsonRedisTemplate.getExpire(key, TimeUnit.SECONDS);

        // Refresh only if less than 10 minutes left
        if (ttl != null && ttl > 0 && ttl < 600) {
            jsonRedisTemplate.expire(key, TOKEN_TTL_MINUTES, TimeUnit.MINUTES);
        }
    }

    public void deleteToken(String token) {
        jsonRedisTemplate.delete(TOKEN_PREFIX + token);
    }
}
