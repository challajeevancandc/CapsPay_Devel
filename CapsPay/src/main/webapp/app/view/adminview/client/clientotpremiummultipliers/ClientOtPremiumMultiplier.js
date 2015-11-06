/**
 * Client - Client OT Premium multiplier detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientotpremiummultipliers.ClientOtPremiumMultiplier',
				{
					extend : 'Ext.container.Container',
					xtype : 'client-clientotpremiummultiplier',
					title : 'Client OT Premium Multipliers',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.adminview.client.clientotpremiummultipliers.ClientOtPremiumMultiplierModel',
							'CapsPay.view.adminview.client.clientotpremiummultipliers.ClientOtPremiumMultiplierController',
							'CapsPay.view.adminview.client.clientotpremiummultipliers.ClientOtPremiumMultiplierForm' ],
					controller : 'client-clientotpremiummultiplier-viewctrl',
					viewModel : {
						type : 'client-clientotpremiummultiplier-viewmodel'
					},
					// added property to get the grid object and form 
					// dynamically
					gridReference : 'clientOtPremiumMultiplierGrid',
					formReference : 'clientOtPremiumMultiplierForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},

					items : [
							{
								xtype : 'customgrid',
								// this model name property is used to add column level filter based
								// upon model data type
								modelName : 'CapsPay.model.client.ClientOtPremiumMultiplier',
								reference : 'clientOtPremiumMultiplierGrid',
								tbar : [
										{
											xtype : 'combo',
											selectOnFocus : true,
											fieldLabel : 'OT based on (hours)',
											cls : 'tbLblCls',
											labelSeparator : '',
											valueField : 'value',
											displayField : 'value',
											name : 'otPremiumBasedOn',
											emptyText : 'Select hours...',
											reference : 'otBasedOnHrsCombo',
											queryMode : 'local',
											width : '60%',
											labelWidth : 150,
											maxWidth : 300,
											maxLength : 4,
											bind : {
												store : '{otBasedOnHoursComboList}'
											},
											listeners : {
												select : 'onOtBasedOnHoursSelect'
											}

										},
										{
											xtype : 'tbseparator'
										},
										{
											xtype : 'checkbox',
											fieldLabel : 'Show System Default',
											cls : 'tbLblCls',
											labelSeparator : '',
											labelWidth : 130,
											maxWidth : 160,
											width : '40%',
											inputValue : 1,
											uncheckedValue : 0,
											reference : 'cbIsShowSystemDefault',
											name : 'isShowSystemDefault',
											listeners:{
												change:'onOtBasedOnHoursSelect'
											}
										}],
								columns : [ {
									xtype : 'rownumberer'
								}, {
									text : 'Client Ot Premium Multiplier Id',
									minWidth : 130,
									hidden : true,
									dataIndex : 'clientOtPremiumMultiplierId'
								}, {
									text : 'ClientId',
									minWidth : 130,
									hidden : true,
									dataIndex : 'clientId'
								}, {
									text : 'Ot Premium Based On',
									minWidth : 130,
									hidden : true,
									dataIndex : 'otPremiumBasedOn'
								}, {
									text : 'Reg. Mult',
									minWidth : 130,
									flex : 1,
									dataIndex : 'htgMultiplier'
								}, {
									text : 'OT Premium Mult',
									minWidth : 130,
									flex : 1,
									dataIndex : 'otPremiumMultiplier'
								}, {
									text : 'OT Premium Mult Decimal',
									minWidth : 200,
									renderer:  Ext.util.Format.numberRenderer('0.000000'),
									flex : 1,
									dataIndex : 'otPremiumMultiplierDecimal'
								}, {
									text : 'Update Count',
									minWidth : 100,
									hidden : true,
									dataIndex : 'updateCount'
								}, {
									text : 'Update User',
									minWidth : 100,
									hidden : true,
									dataIndex : 'updateUser'
								}, {
									text : 'Update DateTime',
									minWidth : 150,
									hidden : true,
									dataIndex : 'updateDatetime',
									flex : 1
								} ],
								region : 'center',
								bind : {
									store : '{clientOtPremiumMultiplierList}'
								},
								flex : 3,
								split : true
							}, {
								xtype : 'client-clientotpremiummultiplierForm',
								url : 'clientOtPremiumMultiplierController/saveOrUpdateClientOtPremiumMultiplier',
								region : 'south',
								flex : 2,
								maxHeight : 210,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								permissionType : 'ClClientOtPremMult',
								reference : 'clientOtPremiumMultiplierForm'
							}

					],
					listeners:{
						afterrender:'populateOtBasedOnHours'
					}
				});