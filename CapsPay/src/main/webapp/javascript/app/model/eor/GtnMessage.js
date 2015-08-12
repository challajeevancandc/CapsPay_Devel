/**
 * Main->Eor-GtnMessage model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.GtnMessage', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'idMessage'
			},
			{
				name : 'processType'
			},
			{
				name : 'severity'
			},
			{
				name : 'idTimecardHeader'
			},
			{
				name : 'idBatch'
			},
			{
				name : 'messages'
			} ]
});