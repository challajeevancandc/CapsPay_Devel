/**
 * This is OtherPayDefinition form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.otherpaydefinition.OtherPayDefinitionForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm',
							'CapsPay.view.common.CustomCombo' ],
					xtype : 'system-otherpaydefinitionform',
					isDuplicateBtn : false,
					autoScroll : true,
					bodyPadding : 10,
					defaults : {
						xtype : 'customtextfield',
						layout : 'anchor'
					},
					fieldDefaults : {
						// msgTarget : 'side',
						labelSeparator : '',
						labelWidth : 150,
						anchor : '100%'
					},
					items : [
					/* hidden field value is used to save the form */
					{
						xtype : 'customtextfield',
						fieldLabel : 'Other Pay Definition Id',
						name : 'otherPayDefinitionId',
						hidden : true
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'UpdateCount',
						hidden : true,
						name : 'updateCount'
					},
					/* end */
					{
						fieldLabel : 'Other Pay Code',
						maxWidth : 240,
						maxLength : 45,
						allowBlank : false,
						name : 'otherPayCode'
					}, {
						xtype : 'customtextarea',
						fieldLabel : 'Description',
						maxWidth : 500,
						name : 'description'
					}, {
						fieldLabel : 'Am Pay Code',
						maxWidth : 240,
						maxLength : 5,
						name : 'amPayCode'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Scale Rate',
						maxWidth : 240,
						decimalPrecision : 4,
						maxLength : 9,
						name : 'scaleRate'
					}, {
						xtype : 'checkbox',
						inputValue : 1,
						uncheckedValue : 0,
						fieldLabel : 'Affects Ot Rate',
						name : 'isAffectsOtRate'
					}, {
						xtype : 'checkbox',
						inputValue : 1,
						uncheckedValue : 0,
						fieldLabel : 'Pay x Daily Rate',
						// anchor:'40%',
						name : 'isPayUsingOccScaleRate'
					}, {
						xtype : 'checkbox',
						labelWidth : 150,
						inputValue : 1,
						uncheckedValue : 0,
						fieldLabel : 'Is Supplemental Pay',
						// anchor:'40%',
						name : 'isSupplementalPay'
					}, {
						xtype : 'fieldcontainer',
						anchor : '80%',
						layout : 'hbox',
						items : [ {
							xtype : 'combo',
							selectOnFocus : true,
							fieldLabel : 'Contract',
							valueField : 'contractId',
							displayField : 'contractName',
							reference : 'contractNameCombo',
							width : 300,
							labelWidth : 150,
							queryMode : 'local',
							listConfig : {
								minWidth : 350
							},
							bind : {
								store : '{contractComboList}'
							},
							submitValue : false,
							name : 'contractId',
							listeners : {
								select : 'onContractNameSelect'
							}
						}, {
							xtype : 'customnumberfield',
							width : '25%',
							labelWidth : 120,
							margin : '0 0 0 20',
							decimalPrecision : 4,
							// labelAlign:'top',
							fieldLabel : 'Contract Scale Rate',
							maxLength : 9,
							reference : 'contractScaleRateField',
							submitValue : false,
							name : 'contractScaleRate'
						}, {
							xtype : 'checkbox',
							inputValue : 1,
							uncheckedValue : 0,
							labelWidth : 100,
							fieldLabel : 'Affects Ot Rate',
							margin : '0 0 0 20',
							reference : 'contractAffectsOtRateField',
							submitValue : false,
							name : 'contractAffectsOtRate'
						}

						]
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