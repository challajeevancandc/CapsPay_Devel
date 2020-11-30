/**
 * 
 */
package com.capspay.queue;

/**
 * @author vyella
 *
 */
public enum Priority {
	
	LOW(0),
	NORMAL(10),
	HIGH(100),
	VERYHIGH(250);
	
	int value;

	private Priority(int value) {
		this.value = value;
	}
	
	public int getValue() {
		return value;
	}

}
