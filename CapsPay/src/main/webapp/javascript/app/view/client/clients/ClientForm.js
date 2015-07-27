/**
 * Client - clients form view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.client.clients.ClientForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm'],
					xtype : 'client-clientform',
					bodyPadding : '20 10 20 10',
					autoScroll : true,
					layout : {
						type : 'vbox',
						align : 'stretch',
						pack : 'start'
					},

					items : [
							{
								xtype : 'container',
								layout : 'column',
								items : [
										{
											columnWidth : .4,
											maxWidth : 500,
											xtype:'container',
											layout:{
												type:'vbox',
												pack:'start',
												align:'stretch'
											},
											defaults : {
												labelWidth : 140,
												width : '100%'
											},
											items : [
													{
														xtype : 'customtextfield',
														fieldLabel : 'Client Name',
														maxWidth : 450,
														maxLength : 100,
														allowBlank : false,
														name : 'clientName'
													},
													{
														xtype : 'fieldcontainer',
														layout : {
															type:'hbox',
															//align:'stretch',
															pack:'start'
														},
														defaults:{
															width:'50%',
															labelWidth:140
														},
														items : [
																{
																	xtype : 'customtextfield',
																	fieldLabel : 'Client Number',
																	name : 'clientNumber',
																	allowBlank : false,
																	maxLength : 8,
																	maxWidth:220
																},
																{
																	xtype : 'customtextfield',
																	fieldLabel : 'FIEN Number',
																	margin : '0 0 0 10',
																	labelWidth:100,
																	flex:1,
																	maxWidth:300,
																	name : 'fienNumber'
																}

														]
													},
													{
														xtype : 'combo',
														fieldLabel : 'Client Type',
														name : 'clientType',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig:{
															minWidth:400
														},
														bind : {
															store : '{clietTypeList}'
														},
														maxWidth : 300
													},
													{
														xtype : 'combo',
														fieldLabel : 'Tracking Key Set',
														name : 'trackingKeySetType',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig:{
															minWidth:400
														},
														bind : {
															store : '{trackingKeySetList}'
														},
														maxWidth : 300
													},
													{
														xtype : 'fieldcontainer',
														layout : 'hbox',
														defaults : {
															labelWidth : 140,
															width : '50%'
														},
														items : [
																{
																	xtype : 'combo',
																	fieldLabel : 'Default Department',
																	name : 'defaultDepartment',
																	valueField : 'id',
																	displayField : 'value',
																	maxWidth:300,
																	listConfig:{
																		minWidth:400
																	},
																	queryMode : 'local',
																	bind : {
																		store : '{defaultDepartmentList}'
																	}
																},
																{
																	xtype : 'customtextfield',
																	fieldLabel : 'User Id Prefix',
																	margin : '0 0 0 20',
																	labelWidth:100,
																	maxLength : 9,
																	flex:1,
																	name : 'userIdPrefix'
																}

														]
													},
													{
														xtype : 'fieldcontainer',
														layout : 'hbox',
														defaults : {
															labelWidth : 140,
															//width : '50%',
															inputValue : 1,
															uncheckedValue : 0
														},
														items : [
																{
																	xtype : 'checkbox',
																	fieldLabel : 'Waive Mp',
																	name : 'waiveMp',
																	flex:1//,
																	//maxWidth:300
																},
																{
																	xtype : 'checkbox',
																	labelWidth : 150,
																	maxWidth:200,
																	//flex:1,
																	fieldLabel : 'Use CostCode Mapping',
																	name : 'useCostCodeMapping',
																	margin : '0 0 0 20'
																}

														]
													},
													{
														xtype : 'fieldcontainer',
														layout : {
															type:'hbox',
															align:'stretch',
															pack:'start'
														},
														defaults : {
															labelWidth : 140
														},
														items : [
																{
																	xtype : 'customtextfield',
																	fieldLabel : 'Home Venue',
																	flex:1,
																	//width : '50%',
																	//maxWidth:350,
																	maxLength : 10,
																	name : 'homeVenue'
																},
																{
																	xtype : 'checkbox',
																	fieldLabel : 'Incl Gold Hrs In Week Gty',
																	name : 'inclGoldHrsinWeekGty',
																	margin : '0 0 0 10',
																	maxWidth:350,
																	//flex:1,
																	labelWidth : 170,
																	inputValue : 1,
																	uncheckedValue : 0//,
																	//width : '50%'
																}

														]
													},
													{
														xtype : 'fieldcontainer',
														layout : {
															type:'hbox',
															pack:'start',
															align:'stretch'
														},
														defaults : {
															labelWidth : 140,
															inputValue : 1,
															uncheckedValue : 0
														},
														items : [
																{
																	xtype : 'checkbox',
																	fieldLabel : 'Active',
																	maxWidth:200,
																	width : '35%',
																	name : 'isActive'
																	
																},
																{
																	xtype : 'checkbox',
																	width : '65%',
																	labelWidth : 240,
																	flex:1,
																	fieldLabel : 'Unlock Commercial Job-title Pay-Rates',
																	name : 'isUnlockCommercialOccPayRates',
																	margin : '0 0 0 20'
																}

														]
													},
													{
														xtype : 'combo',
														fieldLabel : 'Report Group',
														name : 'reportGroup',
														allowBlank : false,
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig:{
															minWidth:400
														},
														bind : {
															store : '{reportGroupList}'
														},
														maxWidth : 300
													},
													{
														xtype : 'combo',
														fieldLabel : 'Disk Format',
														name : 'diskFormat',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig:{
															minWidth:400
														},
														bind : {
															store : '{diskFormatList}'
														},
														maxWidth : 300
													},
													{
														xtype : 'combo',
														fieldLabel : 'Cost Group',
														name : 'idCostGroup',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig:{
															minWidth:400
														},
														bind : {
															store : '{costGroupList}'
														},
														maxWidth : 300
													},
													{
														xtype : 'datefield',
														fieldLabel : 'Start Of 1st WorkPeriod (blank or start of 2013)',
														name : 'startOfWorkPeriod',
														value : new Date(),
														format : Helper
																.getDefaultDateFormat(),
														maxWidth : 250
													},
													{
														xtype : 'combo',
														fieldLabel : 'Client Parent',
														name : 'clientParent',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig:{
															minWidth:400
														},
														bind : {
															store : '{clientParentList}'
														},
														maxWidth : 400
													},
													{
														xtype : 'fieldcontainer',
														layout : 'hbox',
														defaults : {
															labelWidth : 140,
															width : '50%',
															inputValue : 1,
															uncheckedValue : 0
														},
														items : [
																{
																	xtype : 'checkbox',
																	fieldLabel : 'Auto Timecard Refresh',
																	name : 'isAutoTimecardRefresh'
																},
																{
																	xtype : 'checkbox',
																	fieldLabel : 'Use Show/Maint',
																	name : 'isUseShow',
																	margin : '0 0 0 20'
																}

														]
													},
													{
														xtype : 'fieldcontainer',
														layout : {
															type:'hbox',
															align:'stretch',
															pack:'start'
														},
														defaults : {
															labelWidth : 140,
															width : '50%'
														},
														items : [
																{
																	xtype : 'customtextfield',
																	fieldLabel : 'External Client Id',
																	maxLength : 40,
																	name : 'externalClientId'
																},
																{
																	xtype : 'customtextfield',
																	fieldLabel : 'External Client Id Len',
																	name : 'externalClientIdLen',
																	flex:1,
																	maxLength : 40,
																	margin : '0 0 0 20'
																}

														]
													}

											]
										},
										{
											columnWidth : .6,
											xtype:'container',
											maxWidth : 650,
											margin:'0 0 0 10',
											layout:{
												type:'vbox',
												align:'stretch',
												pack:'start'
											},
											defaults : {
												labelWidth : 170,
												width : '100%'
											},
											items : [
													{
														xtype : 'customtextfield',
														fieldLabel : 'Client Email',
														maxLength : 50,
														vtype : 'email',
														name : 'clientEmail',
														maxWidth : 500

													},
													{
														xtype : 'fieldcontainer',
														layout : {
															type:'hbox',
															align:'stretch',
															pack:'start'
														},
														defaults : {
															labelWidth : 170,
															width : '40%'
														},
														items : [
																{
																	xtype : 'combo',
																	fieldLabel : 'Caps Coordinators',
																	name : 'capsCoordinator',
																	valueField : 'id',
																	displayField : 'value',
																	queryMode : 'local',
																	maxWidth:400,
																	width : '60%',
																	listConfig:{
																		minWidth:500
																	},
																	bind : {
																		store : '{capsCoordinatorList}'
																	}
																},
																{
																	xtype : 'combo',
																	name : 'capsCoordinator2',
																	valueField : 'id',
																	displayField : 'value',
																	queryMode : 'local',
																	maxWidth:200,
																	listConfig:{
																		minWidth:500
																	},
																	bind : {
																		store : '{capsCoordinatorList}'
																	},
																	margin : '0 0 0 20'
																}

														]
													},
													{
														xtype : 'fieldcontainer',
														layout : {
															type:'hbox',
															align:'stretch',
															pack:'start'
														},
														defaults : {
															labelWidth : 170,
															width : '50%',
															inputValue : 1,
															uncheckedValue : 0
														},
														items : [
																{
																	xtype : 'checkbox',
																	fieldLabel : 'Allow External Use',
																	name : 'isAllowExternalUse',
																	maxWidth:180
																},
																{
																	xtype : 'checkbox',
																	fieldLabel : 'Hide Gross From Project User',
																	name : 'isHideGrossFromProjectUser',
																	margin : '0 0 0 20',
																	labelWidth : 190,
																	maxWidth:220
																}

														]
													},
													{
														xtype : 'combo',
														fieldLabel : 'Default Project Special Rule',
														name : 'defaultProjectSpecialRule',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig:{
															minWidth:500
														},
														bind : {
															store : '{defaultProjectSpecialRuleList}'
														},
														maxWidth : 500
													},
													{
														xtype : 'combo',
														fieldLabel : 'Time Card SOW',
														name : 'timecardSOW',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig:{
															minWidth:500
														},
														bind : {
															store : '{timecardSOWList}'
														},
														maxWidth : 500
													},
													{
														xtype : 'combo',
														fieldLabel : 'Producers Week SOW',
														name : 'timecardSOW',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig:{
															minWidth:500
														},
														bind : {
															store : '{producersWeekSOWList}'
														},
														maxWidth : 500
													},
													{
														xtype : 'fieldcontainer',
														layout : {
															type:'hbox',
															align:'stretch',
															pack:'start'
														},
														defaults : {
															labelWidth : 170,
															width : '50%'
														},
														items : [
																{
																	xtype : 'datefield',
																	fieldLabel : 'Default Producers Wk',
																	name : 'defaultProducersWk',
																	value : new Date(),
																	format : Helper
																			.getDefaultDateFormat(),
																	maxWidth : 300
																},
																{
																	xtype : 'combo',
																	fieldLabel : 'Premium OT',
																	name : 'premiumOT',
																	valueField : 'id',
																	displayField : 'value',
																	queryMode : 'local',
																	margin : '0 0 0 20',
																	bind : {
																		store : '{premiumOTList}'
																	},
																	labelWidth : 80,
																	maxWidth : 300
																}

														]
													},
													{
														xtype : 'combo',
														fieldLabel : 'Billing Pool',
														name : 'billingPool',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig:{
															minWidth:500
														},
														bind : {
															store : '{billingPoolList}'
														},
														maxWidth : 500
													},
													{
														xtype : 'combo',
														fieldLabel : 'Product Line',
														name : 'productLine',
														allowBlank : false,
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig:{
															minWidth:500
														},
														bind : {
															store : '{productLineList}'
														},
														maxWidth : 500
													},
													{
														xtype : 'combo',
														fieldLabel : 'Wc Group',
														name : 'wcGroup',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig:{
															minWidth:500
														},
														bind : {
															store : '{wcGroupList}'
														},
														maxWidth : 500
													},
													{
														xtype : 'combo',
														fieldLabel : 'Check Stub Detail',
														name : 'checkSubDetail',
														valueField : 'id',
														displayField : 'value',
														queryMode : 'local',
														listConfig:{
															minWidth:500
														},
														bind : {
															store : '{checkSubDetailList}'
														},
														maxWidth : 500
													},
													{
														xtype : 'fieldcontainer',
														layout : {
															type:'hbox',
															align:'stretch',
															pack:'start'
														},
														defaults : {
															labelWidth : 170,
															width : '33%'
														},
														items : [
																{
																	xtype : 'checkbox',
																	fieldLabel : 'Force SUI on Res',
																	name : 'isForceSUIOnRes',
																	inputValue : 1,
																	uncheckedValue : 0,
																	maxWidth : 190
																},
																{
																	xtype : 'checkbox',
																	fieldLabel : 'Force WC on Res',
																	name : 'isForceSUIOnRes',
																	inputValue : 1,
																	uncheckedValue : 0,
																	margin:'0 0 0 5',
																	labelWidth : 130,
																	maxWidth : 150
																},
																{
																	xtype : 'combo',
																	fieldLabel : 'Credit Terms',
																	allowBlank : false,
																	name : 'creditTerm',
																	valueField : 'id',
																	displayField : 'value',
																	queryMode : 'local',
																	margin:'0 0 0 5',
																	listConfig:{
																		minWidth:500
																	},
																	bind : {
																		store : '{creditTermsList}'
																	},
																	width : '40%',
																	labelWidth : 135,
																	maxWidth : 320
																}

														]
													},
													{
														xtype : 'fieldcontainer',
														layout : 'hbox',
														defaults : {
															labelWidth : 170,
															width : '33%'
														},
														items : [
																{
																	xtype : 'checkbox',
																	fieldLabel : 'No Billing Cutoffs',
																	name : 'isNoBillingCutoffs',
																	inputValue : 1,
																	uncheckedValue : 0,
																	maxWidth : 190
																},
																{
																	xtype : 'checkbox',
																	fieldLabel : "Don't Bill FUTA CR",
																	name : 'isDontBillFutaCR',
																	inputValue : 1,
																	uncheckedValue : 0,
																	margin:'0 0 0 5',
																	labelWidth : 130,
																	maxWidth : 150
																},
																{
																	xtype : 'customnumberfield',
																	fieldLabel : 'Credit Limit',
																	name : 'creditLimit',
																	margin : '0 0 0 5',
																	decimalPrecision : 2,
																	maxValue : 9999999,
																	margin:'0 0 0 5',
																	width : '40%',
																	labelWidth : 135,
																	maxWidth : 320
																}

														]
													},
													{
														xtype : 'fieldcontainer',
														layout : 'hbox',
														defaults : {
															labelWidth : 170,
															width : '25%'
														},
														items : [
																{
																	xtype : 'checkbox',
																	fieldLabel : 'Allow Employee Punches',
																	name : 'isAllowEmployeePunch',
																	inputValue : 1,
																	uncheckedValue : 0,
																	width : '30%',
																	maxWidth : 190
																},
																{
																	xtype : 'checkbox',
																	fieldLabel : "Force No Fringe Calc",
																	name : 'isForceNoFringeCalc',
																	inputValue : 1,
																	uncheckedValue : 0,
																	margin:'0 0 0 10',
																	labelWidth : 130,
																	maxWidth : 150
																},
																{
																	xtype : 'checkbox',
																	fieldLabel : "Wage Base Per Client",
																	name : 'isWageBasePerClient',
																	inputValue : 1,
																	uncheckedValue : 0,
																	margin:'0 0 0 5',
																	labelWidth : 135,
																	maxWidth : 155
																}
																/*,
																{
																	xtype : 'checkbox',
																	fieldLabel : "Sick Time Accrual",
																	name : 'isSickTimeAccrual',
																	inputValue : 1,
																	uncheckedValue : 0,
																	margin:'0 0 0 5',
																	labelWidth : 115,
																	labelStyle:'padding-right:0px;',
																	maxWidth : 140
																}*/

														]
													},
													{
														xtype : 'checkbox',
														fieldLabel : "Sick Time Accrual",
														name : 'isSickTimeAccrual',
														inputValue : 1,
														uncheckedValue : 0,
														labelWidth : 170,
														maxWidth : 200
													}

											]
										} ]

							}, {
								xtype : 'container',
								layout : 'hbox',
								padding : '5 5 0 0',
								items : [ {
									xtype : 'displayfield',
									fieldLabel : 'Last updated By'
								}, {
									xtype : 'tbspacer',
									width : 5
								}, {
									xtype : 'displayfield',
									name : 'updateUser'
								}, {
									xtype : 'tbspacer',
									width : 50
								}, {
									xtype : 'label',
									text : ' @ '
								}, {
									xtype : 'tbspacer',
									width : 5
								}, {
									xtype : 'displayfield',
									fieldLabel : '',
									name : 'updateDatetime'
								}, {
									xtype : 'tbspacer',
									width : 50
								}, {
									xtype : 'displayfield',
									fieldLabel : 'CreatedOn',
									name : 'createdDatetime'
								}

								]
							} ]
				});