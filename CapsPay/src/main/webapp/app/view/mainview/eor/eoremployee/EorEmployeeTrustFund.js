/**
 * Main's eor - Eor Employee -> TrustFund view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeTrustFund', {
	extend : 'Ext.container.Container',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters'],
	xtype : 'eoremployee-trustfund',
	// added property to get the grid object and form dynamically
	gridReference : 'eoremployeetrustfundGrid',
	formReference : 'eoremployeetrustfundForm',
	//bodyPadding : '10 10 20 10',
	autoScroll : true,
	// End
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'form',
		border : false,
		reference : 'eorEmployeeTrustFundForm',
		bodyPadding : 5,
		margin : '5 5',
		defaults : {
			labelSeparator : '',
			labelWidth : 120
		},
		layout : {
			type : 'vbox',
			align : 'stretch',
			pack : 'start'
		},
		items : [{
			xtype : 'grid',
			reference : 'eorEmployeeMinorTrustFundGrid',
			modelName : 'CapsPay.model.eor.EorEmployeeMinorTrustFund',
			// margin : '5 0 0 0',
			// width : '85%',
			height : 150,
			border : true,
			autoScroll : true,
			columns : [{
				text : 'State',
				dataIndex : 'state',
				// flex : 1,
				minWidth : 90
			}, {
				text : 'Active',
				dataIndex : 'isActive',
				// flex : 1,
				minWidth : 60
			}, {
				text : 'Effective Date',
				dataIndex : 'effectiveDate',
				// flex : 1,
				minWidth : 120
			}, {
				text : 'Expiry Date',
				dataIndex : 'expiryDate',
				// flex : 1,
				minWidth : 120
			}, {
				text : 'Account Number',
				dataIndex : 'accountNumber',
				// flex : 1,
				minWidth : 120
			}, {
				text : 'Vendor No',
				dataIndex : 'vendorNumber',
				// flex : 1,
				minWidth : 100
			}, {
				text : 'Vendor Name',
				dataIndex : 'vendorName',
				flex : 1,
				minWidth : 100
			}, {
				text : 'Vendor No2',
				dataIndex : 'vendor2Number',
				// flex : 1,
				minWidth : 100
			}, {
				text : 'Vendor2 Name',
				dataIndex : 'vendor2Name',
				flex : 1,
				minWidth : 100
			}, {
				text : 'Outstanding Credit',
				dataIndex : 'outStandingCredit',
				// flex : 1,
				minWidth : 100,
				renderer : function(value) {
					return '$' + value;
				}
			}],
			bind : {
				store : '{eorEmployeeTrustFundListTab}'
			},
			listeners : {
				itemclick : 'onEorEmployeeMinorTrustFundGridSelection'
			},
			flex : 1,
			split : true
		}, {
			xtype : 'form',
			border : false,
			reference : 'eorEmployeeMinorTrustFundForm',
			url : 'eorEmployeeController/saveOrUpdateEorEmployeeMinorTrustFund',
			items : [{
				xtype : 'fieldcontainer',
				margin : '5 5',
				layout : {
					type : 'hbox',
					pack : 'center'
				},
				items : [{
					xtype : 'button',
					text : 'Add / Update',
					reference : 'addEorEmployeeMinorTrustFund',
					handler : 'onAddUpdateEorEmployeeMinorTrustFundBtnClick'// onSaveBtnClick
				}, {
					xtype : 'button',
					text : 'Clear',
					margin : '0 0 0 10',
					handler : 'onClearEorEmployeeMinorTrustFundBtnClick'
				}, {
					xtype : 'button',
					text : 'Delete',
					margin : '0 0 0 10',
					disabled : true,
					reference : 'deleteEorEmployeeMinorTrustFund',
					handler : 'onDeleteEorEmployeeMinorTrustFundBtnClick'
				}]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					xtype : 'fieldcontainer',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 110,
						labelSeparator : ''
					},
					items : [{
						xtype : 'customtextfield',
						fieldLabel : 'eorEmployeeMinorTrustFund Id',
						hidden : true,
						name : 'eorEmployeeMinorTrustFundId',
						anchor : '70%'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'UpdateCount',
						hidden : true,
						name : 'updateCount',
						anchor : '70%'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'effectiveDate',
						hidden : true,
						name : 'effectiveDate',
						anchor : '70%'
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'State',
						valueField : 'state',
						displayField : 'state',
						queryMode : 'local',
						forceSelection : true,
						width : 200,
						bind : {
							store : '{minorTrustFundComboList}'
						},
						listConfig : {
							minWidth : 200
						},
						reference : 'stateMinorTrustFund',
						allowBlank : false,
						name : 'state',
						listeners : {
							select : 'onMinorTrustFundComboSelect'
						}
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Expiry Date',
						width : 300,
						reference : 'expiryDateMinorTrustFund',
						name : 'expiryDate'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Account',
						width : 300,
						name : 'accountNumber'
					}, {
						xtype : 'fieldcontainer',
						margin : '10 0 0 0',
						layout : {
							type : 'hbox',
							pack : 'start'
						},
						defaults : {
							labelSeparator : ''
						},
						items : [{
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Id',
							labelWidth : 110,
							width : 220,
							hidden : true,
							reference : 'vendorIdMTF',
							name : 'vendorId'
						}, {
							xtype : 'textfield',
							fieldLabel : 'Vendor Number',
							labelWidth : 110,
							hideTrigger : true,
							width : 200,
							reference : 'vendorNumberMTF',
							name : 'vendorNumber',
							listeners : {
								change : 'onVendorNumberChange',
								specialkey : 'onVendorNumberEnterClick'
							}
						}, {
							xtype : 'button',
							iconCls : 'magnifier-icon',
							tooltip : 'Find Vendor',
							listeners : {
								click : 'onFindVendorBtnClick'
							}
						}]
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Vendor Name',
						margin : '10 0 0 0',
						labelWidth : 110,
						width : 220,
						reference : 'vendorNameMTF',
						name : 'vendorName'
					}]
				}, {
					xtype : 'fieldcontainer',
					margin : '0 0 0 20',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 120,
						labelSeparator : ''
					},
					items : [{
						xtype : 'checkbox',
						fieldLabel : 'Active',
						inputValue : 1,
						uncheckedValue : 0,
						checked : true,
						name : 'isActive'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Withhold %',
						width : 250,
						reference : 'withholdPercentMTF',
						name : 'withholdPercent'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Minimum Contract if any',
						width : 280,
						reference : 'minimumContractMTF',
						name : 'minimumContract'
					}, {
						xtype : 'fieldcontainer',
						layout : {
							type : 'hbox',
							pack : 'start'
						},
						defaults : {
							labelSeparator : ''
						},
						items : [{
							xtype : 'customtextfield',
							fieldLabel : 'Vendor2 Id',
							labelWidth : 120,
							width : 220,
							hidden : true,
							reference : 'vendor2IdMTF',
							name : 'vendor2Id'
						}, {
							xtype : 'textfield',
							fieldLabel : 'Vendor2 Number',
							labelWidth : 120,
							hideTrigger : true,
							width : 200,
							reference : 'vendor2NumberMTF',
							name : 'vendor2Number',
							listeners : {
								change : 'onVendorNumber2Change',
								specialkey : 'onVendorNumber2EnterClick'
							}
						}, {
							xtype : 'button',
							iconCls : 'magnifier-icon',
							tooltip : 'Find Vendor',
							listeners : {
								click : 'onFindVendor2BtnClick'
							}
						}]
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Vendor2 Name',
						labelWidth : 120,
						width : 230,
						reference : 'vendor2NameMTF',
						name : 'vendor2Name'
					}]
				}, {
					xtype : 'fieldcontainer',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 110,
						labelSeparator : ''
					},
					items : [{
						xtype : 'displayfield',
						fieldLabel : 'Outstanding Credit',
						width : 300,
						value : '$0',
						name : 'outstandingCredit'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Bank Name',
						width : 300,
						maxLength : 45,
						reference : 'bankNameMTF',
						name : 'bankName',
						listeners : {
							change : 'onBankNameChange',
						}
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Bank Address',
						width : 300,
						maxLength : 50,
						reference : 'bankAddressMTF',
						name : 'bankAddress',
						disabled : true
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'City',
						width : 300,
						maxLength : 50,
						reference : 'bankcityMTF',
						name : 'bankCity',
						disabled : true
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'State',
						valueField : 'state',
						displayField : 'state',
						queryMode : 'local',
						tpl : Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{state} - {name}', '</div>', '</tpl>'),
						width : 200,
						bind : {
							store : '{stateComboTrustFundList}'
						},
						listConfig : {
							minWidth : 200
						},
						reference : 'bankStateMTF',
						name : 'bankState',
						disabled : true
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Zip',
						width : 230,
						maxLength : 10,
						reference : 'zipMTF',
						name : 'zip',
						disabled : true
					}]
				}, {
					xtype : 'fieldcontainer',
					margin : '0 0 0 10',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 110,
						labelSeparator : ''
					},
					items : [{
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Bank Route',
						width : 250,
						maxLength : 9,
						minLength : 8,
						reference : 'bankRouteMTF',
						name : 'bankRoute',
						maskType : 'allowNumeric',
						maskRe : /[0-9]/
					}, {
						xtype : 'textfield',
						fieldLabel : 'Bank Account',
						width : 250,
						maxLength : 17,
						name : 'bankAccount',
						reference : 'bankAccountMTF',
						maskRe: /^-?[0-9- ]\d*(\.\d+)?$/
					}, {
						xtype: 'radiogroup',
				        fieldLabel: 'Preferred Payment Method',
				        reference : 'preferredPaymentMethod',
						width : 250,
				        items: [
				            { boxLabel: 'Check',  name: 'preferredPaymentMethod', inputValue: 'Check', checked: true },
				            { boxLabel: 'EFT', name: 'preferredPaymentMethod', inputValue: 'EFT' }
				        ]
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						labelStyle : 'visibility:hidden'
					}]
				}]
			}, {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Updated Userid',
					name : 'userId'
				}, {
					xtype : 'tbspacer',
					width : 90
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					name : 'updateDatetime'
				}]
			}]
		}, {
			xtype : 'grid',
			reference : 'eorEmployeeMinorTrustFundNoteGrid',
			modelName : 'CapsPay.model.common.Notes',
			margin : '10 5 0 5',
			height : 100,
			border : true,
			autoScroll : true,
			columns : [{
				text : 'Comment',
				dataIndex : 'note',
				flex : 1,
				minWidth : 350,
				cellWrap : true
			}, {
				text : 'By',
				dataIndex : 'userId',
				minWidth : 120
			}, {
				text : 'Date',
				dataIndex : 'updateDatetime',
				minWidth : 120
			}],
			bind : {
				store : '{eorEmployeeMinorTrustFundNoteList}'
			},
			flex : 1,
			split : true,
			listeners : {
				itemclick : 'onEorEmployeeMinorTrustFundNoteSelection'
			}
		}, {
			xtype : 'form',
			border : false,
			reference : 'eorEmployeeMinorTrustFundNoteForm',
			url : 'noteController/saveOrUpdateNote',
			margin : '5 5',
			items : [{
				xtype : 'fieldcontainer',				
				layout : {
					type : 'hbox',
					pack : 'center'
				},
				items : [{
					xtype : 'button',
					text : 'Add / Update',
					reference : 'addEorEmployeeMinorTrustFundNote',
					handler : 'onAddUpdateEorEmployeeMinorTrustFundNoteBtnClick'// onSaveBtnClick
				}, {
					xtype : 'button',
					text : 'Clear',
					margin : '0 0 0 10',
					handler : 'onClearEorEmployeeMinorTrustFundNoteBtnClick'
				}, {
					xtype : 'button',
					text : 'Delete',
					margin : '0 0 0 10',
					disabled : true,
					reference : 'deleteEorEmployeeMinorTrustFundNote',
					handler : 'onDeleteEorEmployeeMinorTrustFundNoteBtnClick'
				}]
			}, {
				xtype : 'hiddenfield',
				fieldLabel : 'Note Id',
				name : 'textId',
				width : '80%'
			}, {
				xtype : 'hiddenfield',
				fieldLabel : 'Update Count',
				name : 'updateCount',
				width : '80%'
			}, {
				xtype : 'customtextarea',
				fieldLabel : 'Note',
				labelAlign : 'top',
				// margin : '5 0 0 0',
				allowBlank : false,
				width : '70%',
				height : '20',
				name : 'note'
			}, {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				// anchor : '80%',
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Updated Userid',
					name : 'userId'
				}, {
					xtype : 'tbspacer',
					width : 90
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					name : 'updateDatetime'
				}]
			}]
		}]
	}]
});