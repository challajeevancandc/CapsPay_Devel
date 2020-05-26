package com.capspay.queue.rabbit;


import org.codehaus.jackson.map.ObjectMapper;
import org.springframework.amqp.core.Message;
import org.springframework.amqp.core.MessageListener;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.queue.CommonConsumer;
import com.capspay.service.reports.SubmitReportService;


@Component
public class RabbitMQMessageListener implements MessageListener {

	@Autowired
	SubmitReportService submitReportService;
	
	
    @Override
    public void onMessage(Message message) {
    	String str = new String(message.getBody());
        System.out.println("Got message: " + str);
        ObjectMapper mapper = new ObjectMapper();
        
       /* try {
        	PreInvoiceAuditDto preInvoice = mapper.readValue(str, PreInvoiceAuditDto.class) ;
			preInvoice = submitReportService.generateReports(preInvoice, true);
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}*/
    }

}
