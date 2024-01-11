package com.capspay.controller.awss3;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.nio.file.Path;
import java.nio.file.Paths;

@RestController
@RequestMapping("/s3")
public class S3Controller {
    private final S3Service s3Service;

    @Autowired
    public S3Controller(S3Service s3Service) {
        this.s3Service = s3Service;
    }

    @GetMapping("/uploadFile")
    public String uploadFile() {
        String bucketName = "cnc-capspay-dev-application-generated-reports";
        String s3Path = "uploads/" + System.currentTimeMillis() + "SampleS3-file.txt";
        Path filePath = Paths.get("D:\\My Work\\S3\\SampleS3File.txt");

       String result = s3Service.uploadFile(bucketName, s3Path, filePath);
       System.out.println("S3 file upload = " + result);
        return result;
    }
}
