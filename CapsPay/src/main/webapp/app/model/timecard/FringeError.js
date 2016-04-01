Ext.define('CapsPay.model.timecard.FringeError', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'messageId',
				type  : 'int'
			},
			{
				name : 'batchId',
				type  : 'int'
			},
			{
				name : 'timecardHeaderId',
				type  : 'int'
			},
			{
				name : 'SSN', 
				type  : 'string'
			},
			{
				name : 'computeMessage',
				type  : 'string'
			},
			{
				name : 'processType',
				type  : 'string'
			},
			{
				name : 'severity',
				type  : 'float'
			}
			]
});