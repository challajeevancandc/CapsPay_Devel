/**
 * system's trackingkeyset details
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.system.trackingkeysets.TrackingKeySetDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'system-trackingkeysetdetail',
					title : 'Expense Definition',

					requires : [
							'Ext.container.Container',
							'CapsPay.view.system.trackingkeysets.TrackingKeySetDetailModel',
							'CapsPay.view.system.trackingkeysets.TrackingKeySetDetailController',
							'CapsPay.view.system.trackingkeysets.TrackingKeySetForm' ],
					controller : 'trackingkeysetviewctrl',
					viewModel : {
						type : 'trackingkeysetviewmodel'
					},
					// added property to get the grid object and form xtype
					// dynamically
					gridObjXtype : 'customgrid',
					formObjXtype : 'trackingkeysetform',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [
							{
								xtype : 'customgrid',
								region : 'center',
								titleText : 'Tracking Key Sets',
								columns : [ {
									xtype : 'rownumberer',
									width : 40
								}, {
									text : 'Idtracking Key Set',
									dataIndex : 'id',
									hidden : true
								}, {
									text : 'UpdateCount',
									dataIndex : 'updateCount',
									hidden : true
								}, {
									text : 'Set Name',
									dataIndex : 'setName',
									width : 315
								},

								{
									text : 'Tk1 Name',
									dataIndex : 'tk1Name',
									width : 105
								}, {
									text : 'Tk1 Allow',
									dataIndex : 'tk1Allow',
									width : 14,
									hidden : true
								}, {
									text : 'Tk1 Req',
									dataIndex : 'tk1Req',
									width : 14,
									hidden : true
								},

								{
									text : 'Tk2 Name',
									dataIndex : 'tk2Name',
									width : 105
								}, {
									text : 'Tk2 Allow',
									dataIndex : 'tk2Allow',
									width : 14,
									hidden : true
								}, {
									text : 'Tk2 Req',
									dataIndex : 'tk2Req',
									width : 14,
									hidden : true
								},

								{
									text : 'Tk3 Name',
									dataIndex : 'tk3Name',
									width : 105
								}, {
									text : 'Tk3 Allow',
									dataIndex : 'tk3Allow',
									width : 14,
									hidden : true
								}, {
									text : 'Tk3 Req',
									dataIndex : 'tk3Req',
									width : 14,
									hidden : true
								},

								{
									text : 'Tk4 Name',
									dataIndex : 'tk4Name',
									width : 105
								}, {
									text : 'Tk4 Allow',
									dataIndex : 'tk4Allow',
									width : 14,
									hidden : true
								}, {
									text : 'Tk4 Req',
									dataIndex : 'tk4Req',
									width : 14,
									hidden : true
								},

								{
									text : 'Tk5 Name',
									dataIndex : 'tk5Name',
									width : 105
								}, {
									text : 'Tk5 Allow',
									dataIndex : 'tk5Allow',
									width : 14,
									hidden : true
								}, {
									text : 'Tk5 Req',
									dataIndex : 'tk5Req',
									width : 14,
									hidden : true
								},

								{
									text : 'Tk6 Name',
									dataIndex : 'tk6Name',
									width : 105
								}, {
									text : 'Tk6 Allow',
									dataIndex : 'tk6Allow',
									width : 14,
									hidden : true
								}, {
									text : 'Tk6 Req',
									dataIndex : 'tk6Req',
									width : 14,
									hidden : true
								},

								{
									text : 'Tk7 Name',
									dataIndex : 'tk7Name',
									width : 105
								}, {
									text : 'Tk7 Allow',
									dataIndex : 'tk7Allow',
									width : 14,
									hidden : true
								}, {
									text : 'Tk7 Req',
									dataIndex : 'tk7Req',
									width : 14,
									hidden : true
								},

								{
									text : 'Tk8 Name',
									dataIndex : 'tk8Name',
									width : 105
								}, {
									text : 'Tk8 Allow',
									dataIndex : 'tk8Allow',
									width : 14,
									hidden : true
								}, {
									text : 'Tk8 Req',
									dataIndex : 'tk8Req',
									width : 14,
									hidden : true
								},

								{
									text : 'Tk9 Name',
									dataIndex : 'tk9Name',
									width : 105
								}, {
									text : 'Tk9 Allow',
									dataIndex : 'tk9Allow',
									width : 14,
									hidden : true
								}, {
									text : 'Tk9 Req',
									dataIndex : 'tk9Req',
									width : 14,
									hidden : true
								},

								{
									text : 'Tk10 Name',
									dataIndex : 'tk10Name',
									width : 105
								}, {
									text : 'Tk10 Allow',
									dataIndex : 'tk10Allow',
									width : 14,
									hidden : true
								}, {
									text : 'Tk10 Req',
									dataIndex : 'tk10Req',
									width : 14,
									hidden : true
								},

								{
									text : '',
									dataIndex : 'dummy',
									width : 100
								}, ],
								bind : {
									store : '{systemTrackingKeySet}'
								},
								flex : 1,
								split : true,
								listeners : {
									itemclick : 'onTrackingKeySetSelect'
								}
							},
							{
								xtype : 'trackingkeysetform',
								url : 'trackingKeySetController/saveOrUpdateTrackingKeySet',
								region : 'south',
								flex : 1,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								reference : 'trackingkeysetform'
							}

					]
				});