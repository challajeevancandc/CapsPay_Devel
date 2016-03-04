package com.capspay.utils;

public enum InvoiceGroupStatusEnum {
		Open
		,Running
		,CalcBilling
		,Processed
		,Errored
		,Finalized
		,InQueue //Used by PreInvBatchProcessService
		,ToQueue //Used by PreInvBatchProcessService
		;
}
