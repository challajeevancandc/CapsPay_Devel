package com.capspay.controller.awss3;

import com.capspay.service.awsS3.S3Service;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
public class S3Controller {
    private final S3Service s3Service;

    @Autowired
    public S3Controller(S3Service s3Service) {
        this.s3Service = s3Service;
    }

    @RequestMapping(value = "/s3/sendtoS3", method = RequestMethod.GET, headers = "Accept=application/json")
    public ResponseEntity<Map<String,String>> sendtoS3(@RequestParam("sourcePath") String sorcePath, @RequestParam("fileName") String fileName) throws Exception {
        return s3Service.sendtoS3(sorcePath, fileName);
    }

    @RequestMapping(value = "/s3/getFromS3", method = RequestMethod.GET, headers = "Accept=application/json")
    public ResponseEntity<byte[]> getFromS3(@RequestParam("fileKey") String fileKey) throws Exception {
        return s3Service.getFromS3(fileKey);
    }
}
