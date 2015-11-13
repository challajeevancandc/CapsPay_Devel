/**
 * setup cost group details model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.CostGroupDetail', {
	extend : 'Ext.data.Model',
	idProperty : 'costGroupDetailId',
	fields : [
			{
				name : 'costGroupDetailId',
				type : 'int'
			},
			{
				name : 'costGroupId',
				type : 'int'
			},
			{
				name : 'costCodeId',
				type : 'int'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'categoryTypeId',
				type : 'int'
			},
			{
				name : 'eorId',
				type : 'int'
			},
			{
				name : 'costGroup',
				type : 'string'
			},
			{
				name : 'accountType',
				type : 'string'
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
				name : 'categoryType',
				type : 'string'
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
				name : 'userId',
				type : 'string'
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