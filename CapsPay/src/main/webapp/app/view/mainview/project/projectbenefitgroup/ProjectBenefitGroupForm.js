/**
 * This is ProjectBenefitGroup form view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectbenefitgroup.ProjectBenefitGroupForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm', 'CapsPay.view.common.CustomCombo'],
	xtype : 'project-projectbenefitgroupform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : '5 10 5 10',
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 130
	},
	items : [
	/* hidden field is used to save/update/delete the form */
	{
		fieldLabel : 'Project Benefit Grp Id',
		hidden : true,
		name : 'projectBenefitGroupId'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end hidden field */
	{
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		items : [{
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Benefit Group',
			valueField : 'benefitGroupId',
			displayField : 'benefitGroup',
			bind : {
				store : '{benefitGroupComboList}'
			},
			listConfig : {
				minWidth : 200
			},
			width : '25%',
			maxWidth : 250,
			labelWidth : 130,
			queryMode : 'local',
			reference : 'benefitGroupCmb',
			forceSelection : true,
			allowBlank : false,
			name : 'benefitGroupId',
			listeners : {
				change : 'onBenefitGroupSelect'
			}
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 20',
			fieldLabel : 'Description',
			allowBlank : false,
			width : '55%',
			name : 'description',
			reference : 'refDescription'
		}]
	}, {
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		items : [{
			xtype : 'customtextfield',
			fieldLabel : 'Benefit Group Id',
			maxWidth : 250,
			labelWidth : 130,
			maxLength : 10,
			width : '25%',
			name : 'benefitGrpId'
		}, {
			xtype : 'customtextfield',
			margin : '0 0 0 20',
			fieldLabel : 'Signatory Name',
			maxLength : 90,
//			allowBlank : false,
			width : '30%',
			name : 'signatoryName',
			reference : 'refSignatoryName'
		}]
	/*
		xtype : 'customtextfield',
		fieldLabel : 'Benefit Group Id',
		maxWidth : 250,
		maxLength : 10,
		width : '25%',
		name : 'benefitGrpId'*/
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Picture Length',
		maxWidth : 200,
		maxLength : 5,
		width : '20%',
		name : 'pictureLength'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Other Rate',
		maxLength : 5,
		maxWidth : 200,
		width : '20%',
		name : 'otherRate'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Benefit Project',
		bind : {
			store : '{benefitProjectList}'
		},
		maxWidth : 250,
		valueField : 'lookupId',
		displayField : 'value',
		width : '25%',
		queryMode : 'local',
		name : 'benefitProjectId',
		reference : 'benefitProjectListCmb'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Benefit Sub Project',
		bind : {
			store : '{benefitSubProjectList}'
		},
		maxWidth : 250,
		valueField : 'lookupId',
		displayField : 'value',
		width : '25%',
		queryMode : 'local',
		name : 'benefitSubProjectId',
		reference : 'benefitSubProjectListCmb'
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'XML Contract Type',
		bind : {
			store : '{xmlContractTypeList}'
		},
		listConfig : {
			minWidth : 200
		},
		maxWidth : 250,
		valueField : 'xmlContractTypeId',
		displayField : 'xmlContractTypeName',
		width : '25%',
		queryMode : 'local',
		name : 'xmlContractTypeId',
		disabled : true,
		reference : 'xmlContractTypeCmb'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			labelWidth : 140,
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'userId'
		}, {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 15,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'updateDatetime'
		}]
	}]
});