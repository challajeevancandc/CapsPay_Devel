package com.capspay.utils;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.Arrays;
import java.util.Base64;

import javax.crypto.Cipher;
import javax.crypto.spec.SecretKeySpec;

import org.apache.commons.codec.digest.DigestUtils;

 
public class AES {
 
    private static SecretKeySpec secretKey;
    private static byte[] key;
    private static final String CRYPTO_ALGORITHM_SH = "SHA-256";
    private static final String CRYPTO_ALGORITHM_AES = "AES";
    private static final String ENCRYPT_STRING = "QAOMi09ez3DvKaER45WATgMCpYTsj6LCUS0cX6Usrw+kRSLiREwzUHremdtHdG7k";
    private static final String SECRET_STRING = "test";
    private static final Integer NEW_LENGTH = 16;
 
    public static void setKey(String myKey)
    {
        MessageDigest sha = null;
        try {
            key = myKey.getBytes(StandardCharsets.UTF_8);
            sha = MessageDigest.getInstance(CRYPTO_ALGORITHM_SH);
            SecureRandom rand = new SecureRandom();
          	byte[] salt = new byte[32];
          	rand.nextBytes(salt); 
          
          	sha.update(salt);
          	sha.update(key); 
          
          	key = sha.digest();
            key = Arrays.copyOf(key, NEW_LENGTH);
            secretKey = new SecretKeySpec(key, CRYPTO_ALGORITHM_AES);
        }
        catch (NoSuchAlgorithmException e) {
            e.printStackTrace();
        }
    }
 
    public static String encrypt(String strToEncrypt, String secret)
    {
        try
        {
        	secret = DigestUtils.sha256Hex(secret);
            setKey(secret);
            Cipher cipher = Cipher.getInstance("AES/ECB/PKCS5Padding");
            cipher.init(Cipher.ENCRYPT_MODE, secretKey);
            return Base64.getEncoder().encodeToString(cipher.doFinal(strToEncrypt.getBytes(StandardCharsets.UTF_8)));
        }
        catch (Exception e)
        {
            System.out.println("Error while encrypting: " + e.toString());
        }
        return null;
    }
 
    public static String decrypt(String strToDecrypt, String secret)
    {
        try
        {
        	secret = DigestUtils.sha256Hex(secret);
            setKey(secret);
            Cipher cipher = Cipher.getInstance("AES/ECB/PKCS5PADDING");
            cipher.init(Cipher.DECRYPT_MODE, secretKey);
            return new String(cipher.doFinal(Base64.getDecoder().decode(strToDecrypt)));
        }
        catch (Exception e)
        {
            System.out.println("Error while decrypting: " + e.toString());
        }
        return null;
    }
    
    public static void main(String[] args) {
		String str= ENCRYPT_STRING;
		String encryp = AES.encrypt(str, SECRET_STRING);
		System.out.println(encryp);
		System.out.println(AES.decrypt(encryp, str));
		
	}
    
    
}
