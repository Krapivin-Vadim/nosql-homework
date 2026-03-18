package ratelimiter;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.time.Instant;
import java.util.List;
import java.util.stream.Stream;

import redis.clients.jedis.Jedis;
import redis.clients.jedis.JedisPool;
import redis.clients.jedis.Pipeline;

public class RateLimiter {

  private final Jedis redis;
  private final String label;
  private final long maxRequestCount;
  private final long timeWindowSeconds;

  public RateLimiter(Jedis redis, String label, long maxRequestCount, long timeWindowSeconds) {
    this.redis = redis;
    this.label = label;
    this.maxRequestCount = maxRequestCount;
    this.timeWindowSeconds = timeWindowSeconds;
  }

  public boolean pass() {
    // TODO: Implementation

    String key = label + ":SlidingWindow";
    if(!redis.exists(key)){
      redis.zadd(key, 0,  String.valueOf(Instant.now().toEpochMilli()));
    }
    List<String> requests = redis.zrangeByScore(key,
            Instant.now().toEpochMilli() - timeWindowSeconds * 1000,
            Instant.now().toEpochMilli()
    );
    Pipeline deleter = redis.pipelined();
    redis.zrangeByScore(
                    key, 0, Instant.now().toEpochMilli() - timeWindowSeconds * 1000
            )
            .forEach(item -> deleter.zrem(key, item));
    deleter.sync();

    if(requests.size() < maxRequestCount){
      redis.zadd(key, Instant.now().toEpochMilli(), String.valueOf(Instant.now().toEpochMilli()));
      return true;
    };
    return false;
  }

  public static void main(String[] args) {
    JedisPool pool = new JedisPool("localhost", 6379);

    try (Jedis redis = pool.getResource()) {
      RateLimiter rateLimiter = new RateLimiter(redis, "pr_rate", 1, 1);

      BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
      long prev = Instant.now().toEpochMilli();
      long now;

      while (true) {
        try {
          String s = br.readLine();
          if (s == null || s.equals("q")) {
            return;
          }
          boolean passed = rateLimiter.pass();

          now = Instant.now().toEpochMilli();
          if (passed) {
            System.out.printf("%d ms: %s", now - prev, "passed");
            prev = now;
          } else {
            System.out.printf("%d ms: %s", now - prev, "limited");
          }
        } catch (IOException e) {
          e.printStackTrace();
        }
      }

    }
  }
}
