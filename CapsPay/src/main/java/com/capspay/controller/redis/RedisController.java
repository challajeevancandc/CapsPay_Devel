package com.capspay.controller.redis;

import com.capspay.controller.inquiry.BatchInquiryController;
import com.capspay.dto.setup.UnionDto;
import com.capspay.service.redis.RedisService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import java.io.IOException;
import java.util.Map;

@RestController
public class RedisController {

    @Autowired
    RedisService redisService;

    @RequestMapping(value = "/redisController/addEntityInCache", method = RequestMethod.POST, headers = "Accept=application/json")
    public void addEntityInCache(@RequestParam String entityKey, @RequestBody Map<Integer, UnionDto> unionMap) throws Exception {
        redisService.addEntityInCache(entityKey, unionMap);
    }

    @RequestMapping(value = "/redisController/getCachedEntity", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<Integer, UnionDto> getCachedEntity(@RequestParam String entityKey) throws IOException {
        Map<Integer, UnionDto> unionMap =  redisService.getCachedEntity(entityKey, UnionDto.class);
        return unionMap;
    }

    @RequestMapping(value = "/redisController/getCachedKey", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody UnionDto getCachedKey(@RequestParam Integer objKey, @RequestParam String entityKey) throws IOException {
        UnionDto unionObj = redisService.getCachedKey(entityKey, objKey, UnionDto.class);
        return unionObj;
    }

    @RequestMapping(value = "/redisController/deleteCachedKey", method = RequestMethod.POST, headers = "Accept=application/json")
    public void deleteCachedKey(@RequestParam String entityKey,@RequestParam Integer objKey) throws IOException {
        redisService.deleteCachedKey(entityKey, objKey);
    }

    @RequestMapping(value = "/redisController/addKeyInCache", method = RequestMethod.POST, headers = "Accept=application/json")
    public void addKeyInCache(@RequestBody UnionDto unionDto, @RequestParam String entityKey) throws  Exception {
        redisService.addKeyInCache(entityKey, unionDto.getUnionLocalId(), unionDto);
    }

    @RequestMapping(value = "/redisController/updateCachedKey", method = RequestMethod.POST, headers = "Accept=application/json")
    public void updateCachedKey(@RequestBody UnionDto unionDto, @RequestParam String entityKey) throws  Exception {
        redisService.updateCachedKey(entityKey, unionDto.getUnionLocalId(), unionDto);
    }

    @RequestMapping(value = "/redisController/deleteEntity", method = RequestMethod.POST, headers = "Accept=application/json")
    public void deleteEntity(@RequestParam String entityKey) throws IOException {
        redisService.deleteEntity(entityKey);
    }
}
