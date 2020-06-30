/**
 * ConsecDayRules form view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.sohrules.SOHRuleForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'rules-sohrulesform',
	bodyPadding : '5 10 5 10',
	autoScroll : true,
	isDuplicateBtn : true,
	/*layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},*/
	fieldDefaults : {
		labelWidth : 100,
		labelSeparator : ''
	},
	items : [{
		xtype : 'fieldset',
		width : 900,
		border : false,
		layout : {
			type : 'vbox',
			align : 'stretch'
		},
		items : [{
			xtype : 'form',
			reference : 'sohRuleForm',
			border : false,
			autoHeight : true,
			items : [
			/* hidden field is used to save the form */
			{
				xtype : 'hiddenfield',
				name : 'sohRuleId'
			}, {
				xtype : 'hiddenfield',
				name : 'updateCount'
			},
			/* eof the hidden field */
			{
				xtype : 'fieldcontainer',
				layout : 'hbox',
				items : [{
					xtype : 'customtextfield',
					fieldLabel : 'Rule Name',
					width : '100%',
					maxWidth : 600,
					maxLength : 100,
					reference : 'ruleNameField',
					allowBlank : false,
					name : 'ruleName'
				}, {
					xtype : 'checkbox',
					margin : '0 0 0 20',
					labelWidth : 60,
					fieldLabel : 'Is Active',
					reference : 'isActive',
					inputValue : 1,
					uncheckedValue : 0,
					name : 'isActive'
				}]
			}, {
				xtype : 'customtextarea',
				fieldLabel : 'Description',
				grow : true,
				height : 40,
				width : '100%',
				maxLength : 255,
				maxWidth : 600,
				allowBlank : false,
				name : 'description'
			}]
		}]
	}, {
		xtype : 'form',
		border : false,
		reference : 'sohRuleHeaderForm',
		items : [{
			xtype : 'fieldset',
			margin : '0 0 0 0',
			border : '0 0 0 0',
			width : 900,
			items : [{
				xtype : 'hiddenfield',
				name : 'sohRuleHeaderId'
			}, {
				xtype : 'hiddenfield',
				name : 'sohRuleId'
			},{
				xtype : 'fieldcontainer',
				layout : 'hbox',
				defaults : {
					padding : '0 0 0 0'
				},
				items : [{
					xtype : 'datefield',
					fieldLabel : 'Effective Date',
					width : '40%',
					maxWidth : 250,
					allowBlank : false,
					format : Helper.getDefaultDateFormat(),
					reference : 'effectiveDate',
					name : 'effectiveDate'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Effective-Dated Rows',
					valueField : 'effectiveDate',
					displayField : 'effectiveDate',
					labelWidth : 140,
					margin : '0 0 0 10',
					width : '40%',
					maxWidth : 300,
					queryMode : 'local',
					bind : {
						store : '{sohRuleEfectiveDateComboList}'
					},
					submitValue : false,
					reference : 'effectiveDateList',
					name : 'effectiveDate',
					listeners : {
						select : 'onEffectiveDateSelect'
					}
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					allowBlank : false,
					labelWidth : 120,
					margin : '0 0 0 10',
					fieldLabel : 'Work Location',
					bind : {
						store : '{location}'
					},
					listConfig : {
						minWidth : 300
					},
					maxWidth : 400,
					value : 'NY',
					valueField : 'locationCode',
					displayField : 'locationCode',
					queryMode : 'local',
					name : 'workState'
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : 'hbox',
				defaults : {
					padding : '0 0 0 0'
				},
				items : [{
					xtype : 'numberfield',
					fieldLabel : 'Elapsed Hours',
					width : '40%',
					maxWidth : 250,
					//allowBlank : false,
					hideTrigger : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					allowNegative : false,
					allowDecimals : false,
					reference : 'nfElapsedHours',
					name : 'elapsedHours'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Minimum Wage',
					labelWidth : 140,
					margin : '0 0 0 10',
					width : '40%',
					maxWidth : 300,
					maxValue : 99999,
					decimalPrecision : 2,
					reference : 'nfMinimumWage',
					name : 'minimumWage'
				}]
			}]
		},
		/* end of fifth row */
		{
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 10',
			items : [{
				xtype : 'displayfield',
				submitValue : false,
				margin : '0 0 0 5',
				fieldLabel : 'Last updated By'
			}, {
				xtype : 'displayfield',
				submitValue : false,
				name : 'userId'
			}, {
				xtype : 'displayfield',
				submitValue : false,
				labelSeparator : '',
				margin : '0 0 0 10',
				labelWidth : 15,
				fieldLabel : ' @ '
			}, {
				xtype : 'displayfield',
				submitValue : false,
				margin : '0 0 0 10',
				name : 'updateDatetime'
			}]
		}]
	}]
});