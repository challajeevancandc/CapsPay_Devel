/**
 * project - ProjectBenefitGroup model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.ProjectBenefitGroup', {
	extend : 'Ext.data.Model',
	idProperty : 'projectBenefitGroupId',
	fields : [{
		name : 'projectBenefitGroupId',
		type : 'int'
	}, {
		name : 'projectId',
		type : 'int'
	}, {
		name : 'benefitGroupId',
		type : 'int'
	}, {
		name : 'benefitGrpId',
		type : 'string'
	}, {
		name : 'pictureLength',
		type : 'string'
	}, {
		name : 'otherRate',
		type : 'string'
	}, {
		name : 'benefitProject',
		type : 'string'
	}, {
		name : 'benefitSubProject',
		type : 'string'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'createDatetime',
		type : 'date'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'description',
		type : 'string'
	}, {
		name : 'xmlContractTypeId',
		type : 'int'
	}, {
		name : 'xmlContractTypeName',
		type : 'string'
	}, {
		name : 'signatoryName',
		type : 'string'
	}]
});