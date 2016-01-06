/**
 * Main->Eor-GtnMessage model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.GtnMessage', {
	extend : 'Ext.data.Model',
	idProperty : 'messageId',
	fields : [
			{
				name : 'messageId',
				type : 'int'
			},
			{
				name : 'processType',
				type : 'string'
			},
			{
				name : 'severity',
				type : 'string'
			},
			{
				name : 'timecardHeaderId',
				type : 'int'
			},
			{
				name : 'batchId',
				type : 'int'
			},
			{
				name : 'computeMessage',
				type : 'string'
			} ]
});