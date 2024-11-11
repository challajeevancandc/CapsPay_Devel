/**
 *
 */
package com.capspay.util.aws;


import com.capspay.queue.rabbit.ConsumerProcessService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import javax.jms.Connection;
import javax.jms.JMSException;
import javax.jms.MessageConsumer;
import javax.jms.Session;
import java.util.concurrent.Executors;

/**
 * This class is used to consume Paid Gross data
 * @author Mohammed Khaleeq
 *
 */
public class SubmitReportSQSConsumer {
    private static final Logger logger = LoggerFactory.getLogger(SubmitReportSQSConsumer.class);
    private Connection connection;
    private String queueName;
    private ConsumerProcessService consumerProcessService;

    public void processConsumer() throws JMSException, InterruptedException {
        System.out.println("****************************Inside Submit report listener*****************************************");

        Session session = connection.createSession(false, Session.CLIENT_ACKNOWLEDGE);
        System.out.println("Queue Name : "+queueName);
        MessageConsumer messageConsumer = session.createConsumer(session.createQueue(queueName));
        messageConsumer.setMessageListener(new JMSMessageListener(consumerProcessService));
        connection.start();
        Thread.sleep(2000);
    }

    public void close() {
        Executors.newSingleThreadExecutor().execute(new Runnable() {
            public void run() {
                try {
                    connection.stop();
                    connection.close();
                } catch (JMSException e) {
                    // TODO Auto-generated catch block
                    logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
                }
            }
        });
    }


    public void setQueueName(String queueName) {
        this.queueName = queueName;
    }

    public void setConnection(Connection connection) {
        this.connection = connection;
    }

    public void setConsumerProcessService(ConsumerProcessService consumerProcessService) {
        this.consumerProcessService = consumerProcessService;
    }

}
