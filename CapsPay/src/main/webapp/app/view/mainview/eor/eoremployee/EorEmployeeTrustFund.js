/**
 * Main's eor - Eor Employee -> TrustFund view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeTrustFund', {
	extend : 'Ext.container.Container',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters' ],
	xtype : 'eoremployee-trustfund',
	// added property to get the grid object and form dynamically
	gridReference : 'eoremployeetrustfundGrid',
	formReference : 'eoremployeetrustfundForm',
	bodyPadding : '10 10 20 10',
	autoScroll : true,
	// End
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'form',
		border : false,
		reference : 'eorEmployeeTrustFundForm',
		bodyPadding : 5,
		margin : '5 0 0 0',
		defaults : {
			labelSeparator : '',
			labelWidth : 120
		},
		layout : {
			type : 'vbox',
			align : 'stretch',
			pack : 'start'
		},
		items : [ {
			xtype : 'grid',
			reference : 'eorEmployeeMinorTrustFundGrid',
			modelName : 'CapsPay.model.eor.EorEmployeeMinorTrustFund',
			// margin : '5 0 0 0',
			// width : '85%',
			height : 150,
			border : true,
			autoScroll : true,
			columns : [ {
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
					return '$'+value;
				}
			} ],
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
			items : [ {
				xtype : 'fieldcontainer',
				margin : '5 0 0 0',
				layout : {
					type : 'hbox',
					pack : 'center'
				},
				items : [ {
					xtype : 'button',
					text : 'Add / Update',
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
				} ]
			}, {
				xtype : 'fieldcontainer',
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [ {
					xtype : 'fieldcontainer',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 120,
						labelSeparator : ''
					},
					items : [ {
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
					},{
						xtype : 'customtextfield',
						fieldLabel : 'effectiveDate',
						hidden : true,
						name : 'effectiveDate',
						anchor : '70%'
					},{
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'State',
						valueField : 'state',
						displayField : 'state',
						queryMode : 'local',
						forceSelection : true,
						maxWidth : 200,
						// margin : '0 0 0 10',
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
						// margin : '5 0 0 0',
						maxWidth : 300,
						reference : 'expiryDateMinorTrustFund',
						name : 'expiryDate'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Account',
						maxWidth : 300,
						// margin : '0 0 0 10',
						name : 'accountNumber'
					} ]
				}, {
					xtype : 'fieldcontainer',
					margin : '0 0 0 60',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 110,
						labelSeparator : ''
					},
					items : [ {
						xtype : 'checkbox',
						fieldLabel : 'Active',
						inputValue : 1,
						uncheckedValue : 0,
						checked : true,
						margin : '0 0 0 10',
						name : 'isActive'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Withhold %',
						maxWidth : 300,
						margin : '0 0 0 10',
						reference : 'withholdPercentMTF',
						name : 'withholdPercent'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Minimum Contract if any',
						maxWidth : 300,
						margin : '0 0 0 10',
						reference : 'minimumContractMTF',
						name : 'minimumContract'
					} ]
				}, {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 150,
						labelSeparator : ''
					},
					items : [ {
						xtype : 'displayfield',
						fieldLabel : 'Outstanding Credit',
						maxWidth : 300,
						margin : '0 0 0 10',
						value : '$0',
						name : 'outstandingCredit'
					} ]
				} ]
			}, 
			{

				xtype : 'fieldcontainer',
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [ {
					xtype : 'fieldcontainer',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 120,
						labelSeparator : ''
					},
					items : [ {
						xtype : 'fieldcontainer',
						layout : {
							type : 'hbox',
							pack : 'start'
						},
						items : [{
							xtype : 'customtextfield',
							fieldLabel : 'Vendor Id',
							labelWidth : 130,
							// margin : '0 0 0 10',
							maxWidth : 220,
							hidden : true,
							reference : 'vendorIdMTF',
							name : 'vendorId'
						},{
						xtype : 'textfield',
						fieldLabel : 'Vendor Number',
						labelWidth : 120,
						hideTrigger : true,
						// margin : '0 0 0 10',
						maxWidth : 200,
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
					}]}, {
						xtype : 'displayfield',
						fieldLabel : 'Vendor Name',
						labelWidth : 120,
						maxWidth : 220,
						reference : 'vendorNameMTF',
						name : 'vendorName'
					} ]
				}, {
					xtype : 'fieldcontainer',
					margin : '0 0 0 142',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					items : [ {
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
							labelWidth : 130,
							// margin : '0 0 0 10',
							maxWidth : 220,
							hidden : true,
							reference : 'vendor2IdMTF',
							name : 'vendor2Id'
						},{
						xtype : 'textfield',
						fieldLabel : 'Vendor2 Number',
						labelWidth : 120,
						hideTrigger : true,
						// margin : '0 0 0 10',
						maxWidth : 200,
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
					}]}, {
						xtype : 'displayfield',
						fieldLabel : 'Vendor2 Name',
						labelWidth : 100,
						maxWidth : 350,
						reference : 'vendor2NameMTF',
						name : 'vendor2Name'
					} ]
				} ]
			},
			/*{
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox',
					pack : 'start'
				},
				defaults : {
					labelSeparator : ''
				},
				items : [ {
					xtype : 'numberfield',
					fieldLabel : 'Vendor Number',
					labelWidth : 120,
					hideTrigger : true,
					// margin : '0 0 0 10',
					maxWidth : 200,
					name : 'vendorNumber'
				}, {
					xtype : 'button',
					iconCls : 'magnifier-icon',
					tooltip : 'Find Vendor',
					listeners : {
						click : 'onFindVendorBtnClick'
					}
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Vendor Name',
					labelWidth : 100,
					maxWidth : 500,
					margin : '0 0 0 10',
					name : 'vendorName'
				}, {
					xtype : 'numberfield',
					fieldLabel : 'Vendor2 Number',
					labelWidth : 120,
					hideTrigger : true,
					// margin : '0 0 0 10',
					maxWidth : 200,
					name : 'vendor2Number'
				}, {
					xtype : 'button',
					iconCls : 'magnifier-icon',
					tooltip : 'Find Vendor',
					listeners : {
						click : 'onFindVendorBtnClick'
					}
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Vendor2 Name',
					labelWidth : 100,
					maxWidth : 350,
					margin : '0 0 0 10',
					name : 'vendor2Name'
				} ]
			},*/ {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				// anchor : '80%',
				items : [ {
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
				} ]
			} ]
		}, {
			xtype : 'grid',
			reference : 'eorEmployeeMinorTrustFundNoteGrid',
			modelName : 'CapsPay.model.common.Notes',
			margin : '10 0 0 0',
			// width : '85%',
			height : 100,
			border : true,
			autoScroll : true,
			columns : [ {
				text : 'Comment',
				dataIndex : 'note',
				flex : 1,
				minWidth : 350
			}, {
				text : 'By',
				dataIndex : 'userId',
				// flex : 1,
				minWidth : 120
			}, {
				text : 'Date',
				dataIndex : 'updateDatetime',
				// flex : 1,
				minWidth : 120
			} ],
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
			items : [{
			xtype : 'fieldcontainer',
			margin : '5 0 0 0',
			layout : {
				type : 'hbox',
				pack : 'center'
			},
			items : [ {
				xtype : 'button',
				text : 'Add / Update',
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
			} ]
		},{
			xtype : 'hiddenfield',
			fieldLabel : 'Note Id',
			name : 'textId',
			width : '80%'
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'Update Count',
			name : 'updateCount',
			width : '80%'
		},  {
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
			items : [ {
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
			} ]
		}]} ]
	}

	]

});