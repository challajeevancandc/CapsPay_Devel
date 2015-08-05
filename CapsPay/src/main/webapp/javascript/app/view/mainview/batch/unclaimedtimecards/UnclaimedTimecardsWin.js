/**
 * Batch - UnclaimedTimecards window view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.unclaimedtimecards.UnclaimedTimecardsWin',
				{
					extend : 'Ext.window.Window',
					xtype : 'batch-unclaimedtimecard',
					requires : [
							'CapsPay.view.mainview.batch.unclaimedtimecards.UnclaimedTimecardsWinController',
							'CapsPay.view.mainview.batch.unclaimedtimecards.UnclaimedTimecardsWinModel' ],
					controller : 'batch-unclaimedtimecard-viewctrl',
					viewModel : {
						type : 'batch-unclaimedtimecard-viewmodel'
					},
					modal : true,
					autoShow : true,
					width : 850,
					height : 300,
					iconCls : 'timecards-icon',
					title : 'Unclaimed Timecards',
					layout : {
						type : 'vbox',
						align : 'stretch',
						pack : 'start'
					},
					items : [
							{
								xtype : 'label',
								margin : '5 5',
								style : 'font-weight:bold',
								text : 'Please select one or more Unclaimed timecards and press the Add Button.'
							},
							{
								xtype : 'grid',
								autoScroll : true,
								reference : 'unclaimedTimecardListGrid',
								selModel: {
								       selType: 'rowmodel', // rowmodel is the default selection model
								       mode: 'MULTI' // Allows selection of multiple rows
								    },
								flex : 1,
								columns : [ {
									text : 'Last Name',
									dataIndex : 'lastName',
									minWidth : 150
								}, {
									text : 'First Name',
									dataIndex : 'firstName',
									minWidth : 150
								}, {
									text : 'EID',
									dataIndex : 'eid',
									minWidth : 150
								}, {
									text : 'Start of week',
									dataIndex : 'startOfWeek',
									minWidth : 100
								}, {
									text : 'Occ Code',
									dataIndex : 'occCode',
									minWidth : 100
								}, {
									text : 'Job Title',
									dataIndex : 'jobTitle',
									flex : 1,
									minWidth : 150
								} ],
								bind : {
									store : '{currentBatchUnclaimedTimecardList}'
								},
								listeners : {
									itemclick : 'onUnclaimedTimecardSelection'
								}
							} ],
					buttons : [ {
						text : 'Add',
						disabled : true,
						reference : 'unclaimedTimecardAddBtn',
						handler : 'onUnclaimedTimecardAddBtnClick'
					}, {
						text : 'Cancel',
						handler : 'onUnclaimedTimecardCancelBtnClick'
					} ]
				});