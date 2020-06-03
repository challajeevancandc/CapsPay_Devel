package com.capspay.queue.rabbit;


import java.util.Date;
import java.util.List;

import org.springframework.amqp.core.Message;
import org.springframework.amqp.core.MessageListener;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.service.gtn.GtnCheckPrintService;
import com.capspay.utils.ApplicationConstants;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;


@Component
public class ChecksPrintMessageListener implements MessageListener  {

	
	@Autowired
	ConsumeTypeService consumeTypeService;
	

	@Override
	public void onMessage(Message message) {
		System.out.println("Start : " + new Date().toLocaleString());
		String str = new String(message.getBody());
		String type = message.getMessageProperties().getHeaders().get("type")+"" ;
    	try {
			consumeTypeService.processConsumerByType(type, str);
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		System.out.println(message.getMessageProperties().getHeaders().get("test") + "  Got message: " + str);
		System.out.println("End  " + new Date().toLocaleString());
	}

}
