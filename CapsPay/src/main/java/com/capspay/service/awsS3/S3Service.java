package com.capspay.service.awsS3;

import com.amazonaws.services.s3.model.ObjectMetadata;
import org.springframework.http.ResponseEntity;

import java.nio.file.Path;
import java.util.Map;

public interface S3Service {

    public ResponseEntity<Map<String,String>> sendtoS3(String sorcePath, String fileName, ObjectMetadata metadata) throws Exception;

    public ResponseEntity<byte[]> getFromS3(String fileKey, String versionId) throws Exception;
}
