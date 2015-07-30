/**
 * inquiry - MonthlyWageCount model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.inquiry.MonthlyWageCount', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'workStartDate'
			},
			{
				name : 'workEndDate'
			},
			{
				name : 'workState'
			},
			{
				name : 'monthGross'
			},
			{
				name : 'monthCount'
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}]

});