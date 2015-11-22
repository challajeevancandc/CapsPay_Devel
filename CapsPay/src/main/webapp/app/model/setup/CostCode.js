/**
 * setup cost group details model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.CostCode', {
	extend : 'Ext.data.Model',
	idProperty : 'costCodeId',
	fields : [
			{
				name : 'costCodeId',
				type : 'int'
			},
			{
				name : 'eorId',
				type : 'int'
			},
			{
				name : 'tk1Value',
				type : 'string'
			},
			{
				name : 'tk2Value',
				type : 'string'
			},
			{
				name : 'tk3Value',
				type : 'string'
			},
			{
				name : 'tk4Value',
				type : 'string'
			},
			{
				name : 'tk5Value',
				type : 'string'
			},
			{
				name : 'tk6Value',
				type : 'string'
			},
			{
				name : 'tk7Value',
				type : 'string'
			},
			{
				name : 'tk8Value',
				type : 'string'
			},
			{
				name : 'tk9Value',
				type : 'string'
			},
			{
				name : 'tk10Value',
				type : 'string'
			},			
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'accountType',
				type : 'string'
			},
			{
				name : 'categoryTypeId',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});