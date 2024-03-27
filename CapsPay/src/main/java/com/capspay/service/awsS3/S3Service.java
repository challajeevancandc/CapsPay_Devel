package com.capspay.service.awsS3;

import org.springframework.http.ResponseEntity;

import java.nio.file.Path;
import java.util.Map;

public interface S3Service {

    public ResponseEntity<Map<String,String>> sendtoS3(String sorcePath, String fileName, String targetFileName, String targetPath) throws Exception;

    public ResponseEntity<byte[]> getFromS3(String fileKey, String versionId) throws Exception;
}
