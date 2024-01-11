package com.capspay.controller.awss3;
import com.amazonaws.services.s3.AmazonS3;
import com.amazonaws.services.s3.AmazonS3ClientBuilder;
import com.amazonaws.services.s3.model.PutObjectRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.io.ByteArrayInputStream;
import java.nio.file.Path;

@Service
public class S3Service {
    private final AmazonS3ClientBuilder amazonS3ClientBuilder;

    @Autowired
    public S3Service(AmazonS3ClientBuilder amazonS3ClientBuilder) {
        this.amazonS3ClientBuilder = amazonS3ClientBuilder;
    }

    public String uploadFile(String bucketName, String key, Path filePath) {
        String response = "";
        try {
            AmazonS3 amazonS3Client = amazonS3ClientBuilder.build();
            PutObjectRequest request = new PutObjectRequest(bucketName, key, filePath.toFile());
            // Upload the file to S3

            amazonS3Client.putObject(request);
            response = "Dummy file uploaded successfully!";
        } catch (Exception e) {
            e.printStackTrace();
            response = "Error uploading dummy file to S3: " + e.getMessage();
        }
        return response;
    }
}
