/**
 * Batch - Batch Deduction model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.batch.BatchDeduction', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'deductionDate'
			},
			{
				name : 'deductionType'
			},
			{
				name : 'description'
			},
			{
				name : 'calcByValue'
			},
			{
				name : 'vendorNumber'
			},
			{
				name : 'vendorName'
			},
			{
				name : 'calculatedByAmtPercentage'
			},
			{
				name : 'note'
			},
			{
				name : 'tk1'
			},
			{
				name : 'tk2'
			},
			{
				name : 'tk3'
			},
			{
				name : 'tk4'
			},
			{
				name : 'tk5'
			},
			{
				name : 'tk6'
			},
			{
				name : 'tk7'
			},
			{
				name : 'tk8'
			},
			{
				name : 'tk9'
			},
			{
				name : 'tk10'
			},
			{
				name : 'updateUser'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			} ]

});