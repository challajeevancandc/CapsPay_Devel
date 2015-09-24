/**
 * setup DeductionClass model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.common.DeductionClass', {
	extend : 'Ext.data.Model',
	idProperty : 'deductionClassId',
	fields : [
			{
				name : 'deductionClassId'
			},
			{
				name : 'symmetryTaxId'
			},
			{
				name : 'description'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'updateUser'
			},
			{
				name : 'createDatetime'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});