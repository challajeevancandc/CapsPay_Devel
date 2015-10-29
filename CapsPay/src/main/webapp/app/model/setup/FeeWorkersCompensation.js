/**
 * Admin's setup - FeeType model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.FeeWorkersCompensation', {
	extend : 'Ext.data.Model',
	idProperty : 'feeWorkersCompensationId',
	fields : [
			{
				name : 'feeWorkersCompensationId',
				type : 'int'
			},
			{
				name : 'feeTypeId',
				type : 'int'
			},
			{
				name : 'workersCompensationType',
				type : 'string'
			},
			{
				name : 'createDatetime',
				type : 'date'
			},
			{
				name : 'deleted',
				type : 'int'
			},			
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'updateUser',
				type : 'int'
			} ]

});