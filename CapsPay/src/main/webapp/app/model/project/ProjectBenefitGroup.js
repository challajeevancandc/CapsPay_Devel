/**
 * project - ProjectBenefitGroup model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.ProjectBenefitGroup', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'idproject'
			},
			{
				name : 'idBenefitGroup'
			},
			{
				name : 'benefitGrpId'
			},
			{
				name : 'pictureLength'
			},
			{
				name : 'otherRate'
			},
			{
				name : 'benefitProject'
			},
			{
				name : 'benefitSubProject'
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
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			} ]

});