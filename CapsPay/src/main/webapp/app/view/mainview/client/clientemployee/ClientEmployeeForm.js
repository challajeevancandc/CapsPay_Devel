/**
 * This is ClientEmployee
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientemployee.ClientEmployeeForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm', 'CapsPay.view.common.CustomCombo','CapsPay.util.grid.InputMask'],
	xtype : 'client-clientemployeeform',
	autoScroll : true,
	bodyPadding : '5 10 5 10',
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 125
	},
	items : [
	/* hidden field value is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'eorEmployeeId',
		hidden : true,
		name : 'eorEmployeeId'
	}, {
		fieldLabel : 'ClientEmployee Id',
		anchor : '40%',
		maxLength : 15,
		hidden : true,
		name : 'clientEmployeeId'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
		{
		xtype: 'customtextfield',
		fieldLabel: 'originalSsn',
		hidden: true,
		name: 'originalSsn'
		},
		{
		xtype: 'customtextfield',
		fieldLabel: 'originalAmEmployeeNumber',
		hidden: true,
		name: 'originalAmEmployeeNumber'
		},
	/* end */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Last Name',
		maxWidth : 500,
		width : '100%',
		allowBlank : false,
		reference : 'txtLastName',
		name : 'lastName',
		maxLength : 30
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'First Name',
		maxWidth : 500,
		width : '100%',
		allowBlank : false,
		name : 'firstName',
		maxLength : 30
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		items : [{
			xtype : 'textfield',
			fieldLabel : 'SSN',
			maxWidth : 250,
			width : '35%',
			labelWidth : 125,
			name : 'sscn',
			reference : 'txtSsn',
			maskType : 'sscn',
			//add input mask plugin
			plugins : {
				ptype : 'inputmask',
				mask : '999-99-9999'
			},
			emptyText : '___-__-____',
			maxLength : 11,
			enforceMaxLength : true,
			enableKeyEvents : true,
			value : '',
			listeners : {
				change : 'onSsnKeyUp',
				specialkey: 'onSpecialKey',
				keyup:'keyup'
			}
		}, {
			xtype : 'textfield',
			fieldLabel : 'Email',
			margin : '0 0 0 10',
			maxWidth : 240,
			labelWidth : 35,
			name : 'email',
			width : '50%'
		}]
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Corporation',
		name : 'isCorpInd',
		inputValue : 1,
		uncheckedValue : 0
	}, {
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'SUTA State',
		bind : {
			store : '{sutaStateComboList}'
		},
		listConfig : {
			minWidth : 300
		},
		valueField : 'state',
		maxWidth : 250,
		width : '100%',
		displayField : 'name',
		tpl : Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{state} - {name}', '</div>', '</tpl>'),
		queryMode : 'local',
		reference : 'stateCombo',
		name : 'sutaState'
	}, {
		xtype : 'textfield',
		fieldLabel : 'A/M Emp Num (SSN)',
		maxWidth : 250,
		width : '100%',
		name : 'amEmployeeNumber',
			reference : 'amEmployeeNumber',
			//maxLength : 20,
			maskType: 'amEmployeeNumber',
			plugins : {
				ptype : 'inputmask',
				mask : '999-99-9999'
			},
			emptyText : '___-__-____',
			maxLength : 11,
			enforceMaxLength : true,
			enableKeyEvents : true,
			value : '',
			listeners : {
				change : 'amSsnChange',
				specialkey: 'amSsnSpecialKey',
				keyup:'amSsnKeyup'
			}
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			labelWidth : 125,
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