Ext.define('CapsPay.model.rules.MPRuleMeal', {
	extend : 'Ext.data.Model',
	idProperty : 'mpRuleMealId',
	fields : [
			{
				name : 'mpRuleMealId',
				type : 'int'
			},
			{
				name : 'mpRuleDetailId',
				type : 'int'
			},
			{
				name : 'mealNumber',
				type : 'int'
			},
			{
				name : 'mealIntervals',
				type : 'int'
			},
			{
				name : 'mealInterval1Code',
				type : 'string'
			},
			{
				name : 'mealInterval1Amount',
				type : 'float'
			},
			{
				name : 'mealInterval1PayHour',
				type : 'int'
			},
			{
				name : 'mealInterval2Code',
				type : 'string'
			},
			{
				name : 'mealInterval2Amount',
				type : 'float'
			},
			{
				name : 'mealInterval2PayHour',
				type : 'int'
			},
			{
				name : 'mealInterval3Code',
				type : 'string'
			},
			{
				name : 'mealInterval3Amount',
				type : 'float'
			},
			{
				name : 'mealInterval3PayHour',
				type : 'int'
			},
			{
				name : 'mealInterval4Code',
				type : 'string'
			},
			{
				name : 'mealInterval4Amount',
				type : 'float'
			},
			{
				name : 'mealInterval4PayHour',
				type : 'int'
			},
			{
				name : 'mealInterval5Code',
				type : 'string'
			},
			{
				name : 'mealInterval5Amount',
				type : 'float'
			},
			{
				name : 'mealInterval5PayHour',
				type : 'int'
			},
			{
				name : 'mealIntervalXMaximum',
				type : 'int'
			},
			{
				name : 'mealElapsedMinimum',
				type : 'float'
			},
			{
				name : 'mealElapsedMaximum',
				type : 'float'
			},
			{
				name : 'mealLateFlat',
				type : 'float'
			},
			{
				name : 'mealMissedFlat',
				type : 'float'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount',
				type : 'int'
			}, {
				name : 'updateUser',
				type : 'int'
			} ]
});