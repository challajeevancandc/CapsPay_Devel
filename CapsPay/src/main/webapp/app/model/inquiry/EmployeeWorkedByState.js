/**
 * inquiry - EmployeeWorkedByState model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.inquiry.EmployeeWorkedByState', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'isAdjustment'
			},
			{
				name : 'isCheckNumbersAssigned'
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
				name : 'payUnits'
			},
			{
				name : 'grossAmount'
			},
			{
				name : 'workDays'
			},
			{
				name : 'taxableGross'
			},
			{
				name : 'nonTaxableGross'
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