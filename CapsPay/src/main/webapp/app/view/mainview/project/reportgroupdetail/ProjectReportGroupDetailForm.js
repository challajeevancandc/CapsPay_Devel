/**
 * Project - Report Group detail form view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.reportgroupdetail.ProjectReportGroupDetailForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'project-reportgroupdetailform',
	bodyPadding : '5 10 5 10',
	autoScroll : true,
	isResetDefaultBtn : true,
	isDeleteBtn : false,
	layout : {
		type : 'anchor'
	},
	defaults : {
		labelWidth : 140,
		anchor : '100%',
		maxWidth : 700
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Report Group Detail Id',
		hidden : true,
		name : 'reportGroupDetailProjectId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* eof the hidden field */
	{
		xtype : 'displayfield',
		fieldLabel : 'Report',
		maxWidth : 400,
		name : 'reportName',
		value : ''
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Break on Cost Code',
		maxWidth : 150,
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isBreakOnCostCode'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Report Order',
		allowBlank : false,
		maxWidth : 190,
		minValue : 0, // prevents negative numbers
		// Remove spinner buttons, and arrow key and mouse wheel listeners
		hideTrigger : true,
		keyNavEnabled : false,
		mouseWheelEnabled : false,
		maxLength : 2,
		name : 'reportOrder'
	},

	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		fieldLabel : 'Number of copies',
		cls : 'fieldContainerCls',
		width : '100%',
		defaults : {
			xtype : 'numberfield',
			labelAlign : 'top',
			labelSeparator : '',
			minValue : 0, // prevents negative numbers
			value : 0,
			// Remove spinner buttons, and arrow key and mouse wheel listeners
			hideTrigger : true,
			keyNavEnabled : false,
			mouseWheelEnabled : false,
			maxLength : 1,
			allowBlank : false,
			maxWidth : 50,
			width : '30%'
		},
		items : [ {
			fieldLabel : 'Batch',
			name : 'batchCopies'
		}, {
			fieldLabel : 'Edit',
			margin : '0 0 0 20',
			name : 'editCopies'
		}, {
			fieldLabel : 'Invoice',
			margin : '0 0 0 20',
			name : 'invoiceCopies'
		} ]
	},
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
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
		} ]
	} ]

});