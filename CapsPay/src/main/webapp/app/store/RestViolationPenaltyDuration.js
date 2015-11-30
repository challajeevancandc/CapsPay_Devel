Ext.define('CapsPay.store.RestViolationPenaltyDuration', {
    extend: 'Ext.data.Store',

    alias: 'store.restViolationPenaltyDuration',

    fields : [ 'duration', 'durationDesc' ],

    data: { items: [
                    {
						"duration" : "N/A",
						"durationDesc" : "N/A"
					},
					{
						"duration" : "INVADED",
						"durationDesc" : "INVADED - Penalty calculated on Invaded time"
					},
					{
						"duration" : "INVADED R",
						"durationDesc" : "INVADED R - Penalty calculated on Invaded time rounded to full hour"
					},
					{
						"duration" : "INVADEDDIF",
						"durationDesc" : "INVADEDDIF - Penalty calculated on Invaded time minus any paid gross"
					},
					{
						"duration" : "INVADEDD R",
						"durationDesc" : "INVADEDD R - Penalty calculated on Invaded time rounded to full hour minus any paid gross"
					},
					{
						"duration" : "REST",
						"durationDesc" : "REST - Penalty calculated on time until a rest period is received"
					},
					{
						"duration" : "REST DIFF",
						"durationDesc" : "REST DIFF - Penalty calculated on time until a rest period is received minus any paid gross"
					}
    ]},

    proxy: {
        type: 'memory',
        reader: {
            type: 'json',
            rootProperty: 'items'
        }
    }
});
