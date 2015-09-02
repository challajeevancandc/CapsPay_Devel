/**
 * This is NonSymmetry Tax form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'system-nonsymmetrytaxform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : '5 10 5 10',
	layout : {
		type : 'vbox',
		align : 'stretch'
	},
	fieldDefaults : {
		labelWidth : 130,
		labelSeparator : ''
	},
	items : [ {
		xtype : 'container',
		layout : {
			type : 'column'
		},
		items : [ {
			columnWidth : 0.50,
			xtype : 'container',
			maxWidth : 450,
			layout : {
				type : 'vbox',
				pack : 'start',
				align : 'stretch'
			},
			items : [ {
				xtype : 'container',

				layout : {
					type : 'hbox'//,
				//align : 'stretch'
				},
				items : [ {
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					bind :{
						store : '{symmetryTaxTypelist}'
					},
					flex : 1,
					reference : 'cmbTaxType',
					fieldLabel : 'Tax Type'
				}, {
					xtype : 'button',
					iconCls : 'magnifier-icon',
					tooltip : 'Find TaxType',
					listeners : {
						click : 'onFindTaxTypeBtnClick'
					}
				} ]
			}, {
				xtype : 'container',
				margin : '5 0 5  0',
				layout : {
					type : 'hbox',
					align : 'stretch'
				},
				items : [ {
					xtype : 'checkbox',
					fieldLabel : 'Is Active',
					inputValue : 1,
					uncheckedValue : 0,
					width : 235,
					
					checked : true
				}, {
					xtype : 'datefield',
					allowBlank : false,
					flex : 1,
					labelWidth : 100,
					format : Helper.getDefaultDateFormat(),
					reference : 'dtEffectiveDate',
					fieldLabel : 'Effective Date'
				} ]
			},

			{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'EOR',
				maxWidth : 215,
				valueField : 'id',
				//forceSelection : true,
				displayField : 'corpCode',
				queryMode : 'local',
				reference : 'cmbEorList',
				bind : {
					store : '{eorList}'
				}
			}, {
				xtype : 'container',
				layout : {
					type : 'hbox',
					align : 'stretch'
				},
				items : [ {
					xtype : 'combo',
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					bind :{
						store : '{symmetryClientlist}'
					},
					selectOnFocus : true,
					flex : 1,
					fieldLabel : 'Client',
				}, {
					xtype : 'button',
					margin : '0 0 0 20',
					iconCls : 'rightarrow-icon'
				} ]
			}, {
				xtype : 'container',
				margin : '5 0 0 0',
				layout : {
					type : 'hbox',
					align : 'stretch'
				},
				items : [ {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					flex : 1,
					fieldLabel : 'Is Client List Exempt'
				}, {
					xtype : 'button',
					iconCls : 'leftarrow-icon'
				} ]
			} ]
		}, {
			columnWidth : 0.50,
			xtype : 'container',
			maxWidth : 500,
			margin : '0 0 0 20',
			layout : {
				type : 'vbox',
				pack : 'start',
				align : 'stretch'
			},
			items : [ {
				xtype : 'container',
				layout : {
					type : 'hbox'//,
				//align : 'stretch'
				},
				defaults : {
					labelWidth : 150
				},
				items : [ {
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					bind :{
						store : '{symmetryTaxTypelist}'
					},
					flex : 1,
					reference : 'cmbTaxTypeReplace',
					fieldLabel : 'Tax Type to Replace'
				}, {
					xtype : 'button',
					iconCls : 'magnifier-icon',
					tooltip : 'Find TaxType',
					listeners : {
						click : 'onFindTaxTypeBtnClick'
					}
				} ]
			}, {
				xtype : 'checkbox',
				labelWidth : 150,
				inputValue : 1,
				uncheckedValue : 0,
				fieldLabel : 'Replace Other Local Tax'
			}, {
				xtype : 'grid',
				width : 382,
				height : 100,
				margin : '5 0 0 0',
				border : true,
				autoScroll : true,
				columns : [ {
					dataIndex : 'clientName',
					text : 'Client List',
					flex : 1
				} ]
			} ]
		} ]
	},
	//////////////////////////////////////////item 2////////////////////////////////
	{
		xtype : 'container',
		layout : {
			type : 'column'
		},
		items : [ {
			columnWidth : 0.50,
			xtype : 'container',
			maxWidth : 450,
			layout : {
				type : 'vbox',
				pack : 'start',
				align : 'stretch'
			},
			fieldDefaults : {
				labelWidth : 130
			},
			items : [ {
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0,
				fieldLabel : 'All Employee Types Except Corps',
				labelWidth : 130,
				reference : 'cbAllEmployeeTypesExceptCorps',
				name : ''
			}, {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Calc By',
				listConfig : {
					 minWidth : 100
				},
				bind : {
					store : '{calcByList}'
				},
				valueField : 'calcByValue',
				displayField : 'calcByDescription',
				queryMode : 'local',
				maxWidth : 215,
				//forceSelection : true,
				name : 'calcBy'
			}, {
				xtype : 'customnumberfield',
				maxWidth : 215,
				decimalPrecision : 6,
				reference : 'nfTaxRate',
				fieldLabel : 'Tax Rate'
			}, {
				xtype : 'container',
				layout : {
					type : 'column'//,
				//align : 'stretch'
				},
				items : [ {
					columnWidth : 0.50,
					xtype : 'container',
					margin : '0 10 0 0',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [ {
						xtype : 'checkbox',
						inputValue : 1,
						uncheckedValue : 0,
						flex : 1,
						fieldLabel : 'Is Based on Location'
					} ]

				}, {
					columnWidth : 0.50,
					xtype : 'container',
					margin : '0 0 0 10',
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [ {
						xtype : 'checkbox',
						flex : 1,
						inputValue : 1,
						uncheckedValue : 0,
						fieldLabel : 'Is Credit FWT'
					} ]

				} ]
			} ]
		}, {
			columnWidth : 0.50,
			xtype : 'container',
			maxWidth : 500,
			margin : '10 0 0 20',
			layout : {
				type : 'column',
				pack : 'start'
			},

			items : [ {
				columnWidth : 0.50,
				xtype : 'container',
				margin : '0 10 0 0',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				defaults : {
					labelWidth : 150
				},
				items : [ {
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					bind :{
						store : '{employeeTypelist}'
					},
					fieldLabel : 'Employee Type',
					listConfig : {
						 minWidth : 200
					},
					bind : {
						disabled : '{cbAllEmployeeTypesExceptCorps.checked}'
					}
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Calc On',
					listConfig : {
						 minWidth : 200
					},
					bind : {
						store : '{calcOnList}'
					},
					valueField : 'calcOnValue',
					displayField : 'calcOnDescription',
					queryMode : 'local',
					//forceSelection : true,
					name : 'calcOn'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Country',
					//allowBlank : false,
					listConfig : {
						 minWidth : 200
					},
					bind : {
						store : '{countryList}'
					},
					value : Helper.getDefaultCountry(),
					valueField : 'iso',
					displayField : 'name',
					queryMode : 'local',
					name : 'country'
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					fieldLabel : 'Is EOR Tax'
				} ]
			}, {
				columnWidth : 0.50,
				xtype : 'container',
				margin : '0 0 0 10',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				defaults : {
					labelWidth : 150
				},
				items : [ {
					xtype : 'combo',
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					bind :{
						store : '{workersComplist}'
					},
					listConfig : {
						 minWidth : 200
					},
					selectOnFocus : true,
					fieldLabel : 'Workers Comp'
				}, {
					xtype : 'combo',
					valueField : 'id',
					displayField : 'value',
					queryMode : 'local',
					bind :{
						store : '{workersComplist}'
					},
					listConfig : {
						 minWidth : 200
					},
					selectOnFocus : true,
					fieldLabel : 'Exclude Workers Comp'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'State',
					bind : {
						store : '{stateList}'
					},
					listConfig : {
						minWidth : 200
					},
					valueField : 'state',
					displayField : 'name',
					queryMode : 'local',
					name : 'state',
					name : 'locState'//,
					//allowBlank : false
				}, {
					xtype : 'checkbox',
					inputValue : 1,
					uncheckedValue : 0,
					fieldLabel : 'Is Billing Tax'
				} ]
			} ]
		} ]

	},

	/////////////////////////////////////////item 2 end/////////////////////////////

	//////////////////////////item 3///////////////////////////////////////////////
	{
		xtype : 'container',
		layout : {
			type : 'column'
		},
		items : [ {
			columnWidth : 0.50,
			xtype : 'container',
			maxWidth : 450,
			layout : 'column',
			items : [ {
				columnWidth : .50,
				xtype : 'container',
				margin : '0 10 0 0',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [ {
					xtype : 'customnumberfield',
					fieldLabel : 'Wage Min D'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Wage Min W'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Wage Min SM'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Wage Min Q'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Wage Min SA'
				} ]
			}, {
				columnWidth : .50,
				xtype : 'container',
				margin : '0 0 0 10',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				items : [ {
					xtype : 'customnumberfield',
					fieldLabel : 'Wage Base D'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Wage Base W'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Wage Base SM'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Wage Base Q'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Wage Base SA'
				} ]
			} ]
		}, {
			columnWidth : 0.50,
			xtype : 'container',
			maxWidth : 500,
			margin : '0 0 0 20',
			layout : 'column',
			defaults : {
				labelWidth : 150
			},
			items : [ {
				columnWidth : .50,
				xtype : 'container',
				margin : '0 10 0 0',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				defaults : {
					labelWidth : 150
				},
				items : [ {
					xtype : 'customnumberfield',
					style : 'visibility : hidden;',
					fieldLabel : 'Blank'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Wage Min BW'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Wage Min M'
				}, {
					xtype : 'customnumberfield',
					style : 'visibility : hidden;',
					fieldLabel : 'Blank'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Wage Min A'
				} ]
			}, {
				columnWidth : .50,
				xtype : 'container',
				margin : '0 0 0 10',
				xtype : 'container',
				layout : {
					type : 'vbox',
					align : 'stretch'
				},
				defaults : {
					labelWidth : 150
				},
				items : [ {
					xtype : 'customnumberfield',
					style : 'visibility : hidden;',
					fieldLabel : 'Blank'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Wage Base BW'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Wage Base M'
				}, {
					xtype : 'customnumberfield',
					style : 'visibility : hidden;',
					fieldLabel : 'Blank'
				}, {
					xtype : 'customnumberfield',
					fieldLabel : 'Wage Base A'
				} ]
			} ]
		} ]
	},

	////////////////////////item 3 end ////////////////////////////////////////////

	{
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
	}

	]

});
