/**
 * Timecard Fringes window view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.Fringe', {
					extend : 'Ext.window.Window',
					requires : [
							'Ext.grid.Panel',
							'Ext.window.Window',
							'CapsPay.view.mainview.batch.timecards.hourtimecard.FringeModel',
							'CapsPay.view.mainview.batch.timecards.hourtimecard.FringeController' ],
					viewModel : {
						type : 'timecard-fringe-viewmodel'
					},
					controller : 'timecard-fringe-viewctrl',
					modal : true,
					autoShow : true,
					width : 700,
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
						columns : [ {
							text : 'Timecard Fring Id',
							dataIndex : 'timecardFringeId',
							hidden : true,
							minWidth : 150,
							flex : 1
						}, {
							text : 'Contract / Union',
							dataIndex : 'fringeDescription',
							minWidth : 150,
							flex : 1
						}, {
							text : 'Type / Sub-Type',
							dataIndex : 'fringeDescription2',
							flex : 1,
							minWidth : 150
						}, {
							text : 'Amount',
							dataIndex : 'fringeAmount',
							align : 'right',
							flex : 1,
							minWidth : 150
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
										enableToggle : true,
										hidden : ((sessionStorage.getItem("tc_editFringe") == "1") || (sessionStorage.getItem("tc_isMasterAdmin") == "1")) ? false : true,
										listeners : {
												'toggle' : 'onFringeEditBtnClick'
										}
									} ]
						} ]
					} ]
				});