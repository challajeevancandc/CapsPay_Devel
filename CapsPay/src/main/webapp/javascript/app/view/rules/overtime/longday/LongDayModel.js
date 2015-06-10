/**
 * This class is the view model for the overtime long day view  of the application.
 * @author kshahu
 */
Ext.define('CapsPay.view.rules.overtime.longday.LongDayModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.OTRuleModel'],
    alias: 'viewmodel.otlongdayvm',
	stores:{
		/*OT Long Day Rules store declaration*/
		longDayRulesList:{
			model:'CapsPay.model.OTRuleModel',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:CapsPay.util.Helper.getServicePath()+'LongDayRules.json',
		            reader: {
		                type: 'json',
		                rootProperty: 'LongDayRules'
		            }
		        }
		},
		longDayPenaltyList:{
			model:'CapsPay.model.OTRuleModel',
			data:[
			      {"id":"1","value":"1X"},
			      {"id":"2","value":"2X"},
			      {"id":"3","value":"3X"},
			      {"id":"4","value":"PR"},
			      {"id":"5","value":"MC"},
			      {"id":"6","value":"GUAR"},
			      {"id":"7","value":"None"}
			      ]
		},
		dayTypeList:{
			model:'CapsPay.model.OTRuleModel',
			data:[
			      {"id":"1","value":"Hour"},
			      {"id":"2","value":"Day"},
			      {"id":"3","value":"Day/2"},
			      {"id":"4","value":"Day/4"}
			      ]
		}
		/*declaration end*/
	}
});