/*
 * Header view of the application
 * 
 * @author kshahu
 * */

Ext.define('CapsPay.view.header.Header',{
					extend : 'Ext.toolbar.Toolbar',
					requires : [ 
							'Ext.panel.Panel',
							'CapsPay.util.Helper',
							'Ext.toolbar.Toolbar',
							'Ext.button.Button',
							'Ext.form.field.ComboBox',
							'Ext.button.Cycle',
							'CapsPay.view.header.HeaderController',
							'CapsPay.view.header.HeaderModel' ],
					xtype : 'app-header',
					controller : 'headerctrl',
					viewModel : {
						type : 'headerviewmodel'
					},
					layout : {
						type : 'hbox',
						pack : 'start',
						align : 'stretch'
					},
					// enableOverflow:true,
					items : [
							{
								xtype : 'panel',
								width : 250,
								cls : 'logoCls',
								items : [ {
									xtype : 'image',
									alt : 'Company Logo',
									width : 150,
									src : Helper.getAppLogo()
								} ]

							},
							{
								xtype : 'panel',
								border : false,
								flex : 1,
								layout : {
									type : 'vbox',
									align : 'stretch',
									pack : 'start'
								},
								items : [
										{
											xtype : 'toolbar',
											cls : 'appMainHeaderId',
											layout : {
												type : 'hbox',
												align : 'stretch',
												pack : 'start'
											},
											enableOverflow : true,
											items : [
													// change label to display
													// the maintenance message
													{
														xtype : 'label',
														flex : 1,
														html : '<p id="prodMaintenanceMsg" class="capspay marquee"><span>System will be down for a scheduled maintenance from 1st September 2015, 9.00 PM to 3rd September, 2015 9.AM</span></p>'
													},

													// '->',
													{
														xtype : 'label',
														cls : 'fieldLbl',
														text : 'Welcome : '
													},
													{
														xtype : 'label',
														cls : 'fieldLbl',
														itemId : 'loggedInUserDisplayLbl',
														text : 'userName'
													},
													{
														xtype : 'tbspacer',
														width : 10
													},
													{
														xtype : 'button',
														iconCls : 'logout-icon',
														tooltip : 'click to log off',
														listeners : {
															click : 'onLogOffBtnClick'
														}
													},
													{
														xtype : 'tbspacer'
													},
													{
														xtype : 'button',
														iconCls : 'help-icon',
														tooltip : 'click to see user guide',
														listeners : {
															click : 'onHelpBtnClick'
														}
													}

											]
										},
										{
											xtype : 'toolbar',
											cls : 'appMainHeaderId',
											enableOverflow : true,
											// border:false,
											items : [
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'EOR',
														labelSeparator : '',
														forceSelection : true,
														labelWidth : 30,
														margin : '0 0 0 10',
														flex : 1,
														maxWidth : 130,
														valueField : 'eorId',
														displayField : 'corpCode',
														queryMode : 'local',
														itemId : 'headerEorComboItemId',
														reference : 'headerEorCombo',
														bind : {
															store : '{eorComboList}'
														},
														listeners : {
															select : 'onEorSelection'
														}
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														fieldLabel : 'Client',
														labelSeparator : '',
														labelWidth : 35,
														margin : '0 0 0 10',
														flex : 2,
														valueField : 'clientId',
														displayField : 'clientName',
														queryMode : 'local',
														forceSelection : true,
														itemId : 'headerClientComboItemId',
														reference : 'headerClientCombo',
														bind : {
															store : '{clientComboList}'
														},
														listConfig : {
															minWidth : 350
														},
														listeners : {
															select : 'onClientSelect',
															specialkey : 'onClientEnter'
														}
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														labelSeparator : '',
														fieldLabel : 'Project',
														margin : '0 0 0 10',
														labelWidth : 45,
														flex : 1.5,
														valueField : 'projectId',
														displayField : 'projectName',
														queryMode : 'local',
														itemId : 'headerProjectComboItemId',
														reference : 'headerProjectCombo',
														bind : {
															store : '{projectComboList}'
														},
														listConfig : {
															minWidth : 300
														},
														listeners : {
															select : 'onProjectSelect',
															specialkey : 'onProjectEnter'
														}
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														labelSeparator : '',
														fieldLabel : 'Batch',
														margin : '0 0 0 10',
														valueField : 'id',
														displayField : 'name',
														labelWidth : 40,
														maxWidth : 180,
														flex : 1,
														value : 'All Batches',
														queryMode : 'local',
														itemId : 'HeaderBatchTypeItemId',
														reference : 'headerBatchType',
														bind : {
															store : '{batchTypeComboList}'
														},
														listeners : {
															select : 'onBatchTypeSelect'
														}

													/*xtype : 'cycle',
													showText : true,
													menu : {
														items : [ {
															text : 'all batches',
															checked : true
														}, {
															text : 'open batches'
														} ]
													},
													changeHandler : 'onBatchSelectionChange'*/
													},
													{
														xtype : 'combo',
														selectOnFocus : true,
														labelSeparator : '',
														margin : '0 0 0 10',
														flex : 1,
														maxWidth : 250,
														valueField : 'batchId',
														displayField : 'batchDescription',
														queryMode : 'local',
														itemId : 'headerBatchComboItemId',
														reference : 'headerBatchCombo',
														bind : {
															store : '{batchComboList}'
														},
														listeners : {
															select : 'onBatchSelect',
															specialkey : 'onBatchEnter'
														}
													}

											]
										}

								]
							}

					],
					listeners : {
						afterrender : 'afterAppHeaderViewRender'
					}

				});
