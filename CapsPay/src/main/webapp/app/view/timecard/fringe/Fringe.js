/**
 * Timecard Fringes window view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.timecard.fringe.Fringe', {
					extend : 'Ext.window.Window',
					requires : [
							'Ext.grid.Panel',
							'Ext.window.Window',
							'CapsPay.view.timecard.fringe.FringeModel',
							'CapsPay.view.timecard.fringe.FringeController' ],
					viewModel : {
						type : 'timecard-fringe-viewmodel'
					},
					controller : 'timecard-fringe-viewctrl',
					modal : true,
					autoShow : true,
					width : 750,
					height : 500,

					title : 'Fringes',
					layout : {
						type : 'vbox',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'grid',
						reference : 'timecardFringeGrid',
						flex : 1,
						scrollable : true,
						selModel: 'cellmodel',
					    plugins: {
					        ptype: 'cellediting',
					        clicksToEdit: 1
					    },
						columns : [ {
							xtype : 'rownumberer',
							width : 40,
							resizable : true
						} ,{
							text : 'Timecard Fring Id',
							dataIndex : 'timecardFringeId',
							hidden : true,
							minWidth : 150,
							flex : 1
						}, {
							text : 'Contract / Union',
							dataIndex : 'fringeDescription',
							minWidth : 200,
							flex : 1
						}, {
							text : 'Type / Sub-Type',
							dataIndex : 'fringeDescription2',
							flex : 1,
							minWidth : 300
						}, {
							text : 'Amount',
							dataIndex : 'fringeAmount',
							align : 'right',
							renderer : Ext.util.Format.numberRenderer('0.00'),
							width : 150
						} ],
						bind : {
							store : '{timecardFringeList}'
						},
						/*
						 * listeners : { itemclick : 'onEmployeeSelect' },
						 */
						dockedItems : [ {
							xtype : 'toolbar',
							dock : 'bottom',
							items : [
									{
										xtype : 'button',
										text : 'Close',
										handler : 'onFringeCloseBtnClick'
									},
									{
										xtype : 'button',
										text : 'Days',
										handler : 'onFringeDaysBtnClick'
									},
									{
										xtype : 'button',
										text : 'Summed',
										handler : 'onFringeSummedBtnClick'
									},
									{
										xtype : 'button',
										text : 'Edit',
										itemId : 'fringeEditBtnItemId',
										reference : 'fringeEditBtn',
										enableToggle : true,
										hidden : true,
										//hidden : ((sessionStorage.getItem("tc_editFringe") == "1") || (sessionStorage.getItem("tc_isMasterAdmin") == "1")) ? false : true,
										listeners : {
												'toggle' : 'onFringeEditBtnClick'
										}
									} ]
						} ]
					} ],
					listeners : {
						afterrender : 'onFringeViewRender'
					}
				});