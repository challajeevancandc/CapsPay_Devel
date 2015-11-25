/**
 * This is W/c Mapping form
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.workstatus.WorkStatusForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'system-workstatusform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'
	},
	fieldDefaults : {
		labelSeparator : '',
		labelWidth : 150,
		anchor : '100%'
	},
	items : [
	/*hidden field value is used to save the form*/
	{
		fieldLabel : 'Work Status Id',
		maxLength : 15,
		hidden : true,
		name : 'workStatusId'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		value : 0,
		name : 'updateCount'
	},
	/*end*/
	{
		fieldLabel : 'Status shown in list',
		maxLength : 20,
		maxWidth : 300,
		allowBlank : false,
		name : 'workStatusDescription'
	}, {
		xtype : 'combobox',
		fieldLabel : 'Internal Status Code',
		selectOnFocus : true,
		forceSelection : true,
		bind : {
			store : '{dayTypeComboList}'
		},
		valueField : 'dayType',
		displayField : 'dayTypeDescription',
		listConfig : {
			minWidth : 300
		},
		queryMode : 'local',
		allowBlank : false,
		maxWidth : 350,
		name : 'workStatus'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Sort Order',
		minValue : 0,
		hideTrigger : true,
		keyNavEnabled : false,
		mouseWheelEnabled : false,
		allowBlank : false,
		maxWidth : 200,
		maxLength : 4,
		name : 'workStatusOrder'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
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
		} ]
	} ]
});