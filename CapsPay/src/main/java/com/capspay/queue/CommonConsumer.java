/**
 * 
 */
package com.capspay.queue;

import org.springframework.stereotype.Component;

/**
 * @author vyella
 *
 */
@Component
public abstract class CommonConsumer {
	
	public abstract void receiveFromQueue(Object obj);

}
