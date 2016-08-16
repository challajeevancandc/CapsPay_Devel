/**
 * Admin's rules - Night Premium detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.nightpremiumdetail.NightPremiumDetail',
		{
			extend : 'Ext.container.Container',
			xtype : 'rules-nightpremiumdetail',
			title : 'Night Premium Detail',
			requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.adminview.rules.nightpremiumdetail.NightPremiumDetailController', 'CapsPay.view.adminview.rules.nightpremiumdetail.NightPremiumDetailModel',
					'CapsPay.view.adminview.rules.nightpremiumdetail.NightPremiumDetailForm'],
			controller : 'rules-nightpremiumdetail-viewctrl',
			viewModel : {
				type : 'rules-nightpremiumdetail-viewmodel'
			},
			// added property to get the grid object and form xtype dynamically
			gridReference : 'nightPremiumDetailGrid',
			formReference : 'nightPremiumDetailForm',
			// End
			layout : {
				type : 'border',
				align : 'stretch',
				pack : 'start'
			},
			items : [{
				region : 'center',
				xtype : 'customgrid',
				// this model name property is used to add column level filter based
				// upon model data type
				modelName : 'CapsPay.model.rules.NightPremiumDetail',
				reference : 'nightPremiumDetailGrid',
				// titleText : 'Night Premium Detail',
				tbar : [{
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Night Premium',
					cls : 'tbLblCls',
					labelSeparator : '',
					maxWidth : 450,
					emptyText : 'Select Night Premium',
					reference : 'cmbNightPremiumGrid',
					width : '50%',
					valueField : 'nightPremiumId',
					displayField : 'ruleName',
					queryMode : 'local',
					forceSelection : true,
					bind : {
						store : '{nightPremiumComboList}'
					},
					listConfig : {
						minWidth : 300
					},
					name : 'nightPremiumId',
					listeners : {
						select : 'onNightPremiumSelect'
					}
				}],
				columns : [{
					xtype : 'rownumberer',
					width : 40
				}, {
					text : 'NightPremium Detail Id',
					hidden : true,
					minWidth : 100,
					flex : 1,
					dataIndex : 'nightPremiumDetailId'
				}, {
					text : 'NightPremium Id',
					hidden : true,
					minWidth : 100,
					flex : 1,
					dataIndex : 'nightPremiumId'
				}, {
					text : 'Update Count',
					minWidth : 130,
					hidden : true,
					flex : 1,
					dataIndex : 'updateCount'
				}, {
					text : 'Call Begin',
					minWidth : 90,
					width : 100,
					renderer : Ext.util.Format.numberRenderer('0.00'),
					// flex : 1,
					dataIndex : 'calledToWorkBegin'
				}, {
					text : 'Call End',
					minWidth : 70,
					width : 90,
					renderer : Ext.util.Format.numberRenderer('0.00'),
					// flex : 1,
					dataIndex : 'calledToWorkEnd'
				}, {
					text : 'NP Begin',
					minWidth : 80,
					width : 90,
					renderer : Ext.util.Format.numberRenderer('0.00'),
					// flex : 1,
					dataIndex : 'workDayStartBegin'
				}, {
					text : 'NP End',
					minWidth : 70,
					width : 80,
					renderer : Ext.util.Format.numberRenderer('0.00'),
					// flex : 1,
					dataIndex : 'workDayStartEnd'
				}, {
					text : 'Premium %',
					minWidth : 100,
					renderer : Ext.util.Format.numberRenderer('0.00'),
					// flex : 1,
					dataIndex : 'premiumPercentage'
				}, {
					text : 'Max Hourly Rate',
					minWidth : 100,
					width : 130,
					renderer : Ext.util.Format.numberRenderer('0.000000'),
					// flex : 1,
					dataIndex : 'maximumHourlyRate'
				}, {
					text : '1x Only',
					minWidth : 60,
					width : 80,
					// flex : 1,
					dataIndex : 'payOn1xOnly'
				}, {
					text : '1x At',
					minWidth : 60,
					width : 60,
					// flex : 1,
					dataIndex : 'payAt1xOnly'
				}, {
					text : 'Work Only',
					minWidth : 90,
					// flex : 1,
					dataIndex : 'payWorkedOnly'
				}, {
					text : 'Pay GT',
					minWidth : 80,
					width : 80,
					// flex : 1,
					dataIndex : 'payOnGoldTime'
				}, {
					text : 'Incl Trvl AM',
					minWidth : 100,
					// flex : 1,
					dataIndex : 'includeTravelAM'
				}, {
					text : 'Incl Trvl PM',
					minWidth : 100,
					// flex : 1,
					dataIndex : 'includeTravelPM'
				}, {
					text : 'Incl Mkup AM',
					minWidth : 100,
					// flex : 1,
					dataIndex : 'includeMakeupAM'
				}, {
					text : 'Incl Mkup PM',
					minWidth : 100,
					// flex : 1,
					dataIndex : 'includeMakeupPM'
				}, {
					text : 'Update User',
					minWidth : 130,
					hidden : true,
					flex : 1,
					dataIndex : 'updateUser'
				}, {
					text : 'updateDateTime',
					minWidth : 130,
					hidden : true,
					flex : 1,
					dataIndex : 'updateDatetime'
				}],
				bind : {
					store : '{nightPremiumDetailList}'
				},
				flex : 1
			}, {
				xtype : 'rules-nightpremiumdetailform',
				region : 'south',
				url : 'nightPremiumDetailController/saveOrUpdateNightPremiumDetail',
				flex : 1,
				maxHeight : 280,
				split : true,
				collapsible : true,
				hideCollapseTool : true,
				header : false,
				isCopyBtn : false,
				permissionType : 'HgNightPremiumDetail',
				reference : 'nightPremiumDetailForm'
			}]
		});