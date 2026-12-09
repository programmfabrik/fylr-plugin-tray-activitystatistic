class TrayActivityStatisticApp extends TrayApp

    is_allowed: =>
        # only allowed for root-users
        if not ez5.session?.system_rights?['system.root']
            return false
        true

    getActivityTypes: =>
        types = 
            updates:
                label: $$('tray-activitystatistic.bearbeitungen')
                icon: 'fa-pencil'
                eventType: 'OBJECT_UPDATE'
            inserts:
                label: $$('tray-activitystatistic.neuanlagen')
                icon: 'fa-plus'
                eventType: 'OBJECT_INSERT'
            deletes:
                label: $$('tray-activitystatistic.löschungen')
                icon: 'fa-trash'
                eventType: 'OBJECT_DELETE'
            detailViews:
                label: $$('tray-activitystatistic.detailansichten')
                icon: 'fa-eye'
                eventType: 'DETAIL_VIEW'
            search:
                label: $$('tray-activitystatistic.suchen')
                icon: 'fa-search'
                eventType: 'SEARCH'
        return types
        

    getTimeRanges: =>
        now = new Date()
        
        ranges = {
            '1h': 
                label: $$('tray-activitystatistic.letzte_stunde')
                from: new Date(now.getTime() - 60 * 60 * 1000)
                to: now
            ###
            '6h': 
                label: $$('tray-activitystatistic.letzte_6_stunden')
                from: new Date(now.getTime() - 6 * 60 * 60 * 1000)
                to: now
            '12h': 
                label: $$('tray-activitystatistic.letzte_12_stunden')
                from: new Date(now.getTime() - 12 * 60 * 60 * 1000)
                to: now
            ###
            '24h': 
                label: $$('tray-activitystatistic.letzte_24_stunden')
                from: new Date(now.getTime() - 24 * 60 * 60 * 1000)
                to: now
        }
        
        return ranges

    formatDateForAPI: (date) =>
        # Format: 2026-12-08T10:43:00+01:00
        pad = (n) -> if n < 10 then '0' + n else String(n)
        
        year = date.getFullYear()
        month = pad(date.getMonth() + 1)
        day = pad(date.getDate())
        hours = pad(date.getHours())
        minutes = pad(date.getMinutes())
        seconds = pad(date.getSeconds())
        
        # Get timezone offset
        # getTimezoneOffset() returns: UTC minutes - Local minutes
        # If local is UTC+1, it returns -60
        # If local is UTC-5, it returns 300
        offset = -date.getTimezoneOffset()
        offsetHours = pad(Math.abs(Math.floor(offset / 60)))
        offsetMinutes = pad(Math.abs(offset % 60))
        offsetSign = if offset >= 0 then '+' else '-'
        
        return "#{year}-#{month}-#{day}T#{hours}:#{minutes}:#{seconds}#{offsetSign}#{offsetHours}:#{offsetMinutes}"

    fetchActivityStats: (timeRange) =>
        that = @
        
        dateFrom = @formatDateForAPI(timeRange.from)
        
        types = @getActivityTypes()
        typesArray = Object.values(types)

        eventTypes = typesArray.map((type) -> type.eventType).join(',')

        url = "/api/v1/event/list?limit=1000&offset=0&type=#{eventTypes}&date_from=#{encodeURIComponent(dateFrom)}&sort=_id.DESC"
        
        # Get the access token from the session
        accessToken = ez5.session.token ? ez5.session.data.access_token
        
        # Fetch with Bearer token authorization
        return fetch(url, {
            method: 'GET'
            headers:
                'Accept': 'application/json'
                'Authorization': "Bearer #{accessToken}"
        }).then((response) ->
            if not response.ok
                throw new Error("API returned status #{response.status}")
            return response.json()
        ).then((data) ->

            # generate stats-structure from types           
            stats = {}
            for key, type of typesArray
                stats[type.eventType] = 0
            stats.total = 0
            stats.user = []
                        
            if data.objects
                for event in data.objects
                    if stats[event.event.type]? != undefined
                        stats[event.event.type] += 1
                    stats.total += 1
                    if event?.user?._generated_displayname 
                        if not stats.user.includes(event.user._generated_displayname)
                            stats.user.push(event.user._generated_displayname)
            return stats
        ).catch((error) ->
            console.error('Error fetching activity stats:', error)
            return {updates: 0, inserts: 0, deletes: 0, total: 0}
        )

    getActivityStats: =>
        that = @
        ranges = @getTimeRanges()
        
        statsPromises = {}
        for rangeKey, range of ranges
            statsPromises[rangeKey] = that.fetchActivityStats(range)
        
        return Promise.all(Object.values(statsPromises)).then((results) ->
            stats = {}
            keys = Object.keys(statsPromises)
            for rangeKey, idx in keys
                stats[rangeKey] = results[idx]
            return stats
        )

    getTotalCount: =>
        that = @
        
        return that.fetchActivityStats(@getTimeRanges()['1h']).then((stats) ->
            return {total: stats.total, users: stats.user.length}
        ).catch((error) ->
            console.error('Error fetching total count:', error)
            return {total: 0, users: 0}
        )

    createPopupContent: (stats) =>
        ranges = @getTimeRanges()
        types = @getActivityTypes()
        typesArray = Object.values(types)
        
        content = CUI.dom.div('tray-activitystatistic-popup')
        
        # Add time ranges
        for rangeKey, range of ranges
            rangeStats = stats[rangeKey]
            
            rangeDiv = CUI.dom.div('tray-activitystatistic-range')
            
            rangeLabel = CUI.dom.div('tray-activitystatistic-range-label')
            rangeLabel.textContent = range.label + ' (' + rangeStats.total + '/' + rangeStats.user.length + ')'
            CUI.dom.append(rangeDiv, rangeLabel)
            
            # Create two-column layout
            twoColDiv = CUI.dom.div('tray-activitystatistic-twocol')
            
            # Left column
            leftCol = CUI.dom.div('tray-activitystatistic-col')
            for type, idx in typesArray
                if idx < Math.ceil(typesArray.length / 2)
                    statRow = CUI.dom.div('tray-activitystatistic-stat-row')
                    icon = CUI.dom.span('tray-activitystatistic-icon')
                    icon.innerHTML = "<i class='fa #{type.icon}'></i>"
                    CUI.dom.append(statRow, icon)
                    
                    label = CUI.dom.span('tray-activitystatistic-stat-label')
                    label.textContent = "#{type.label}: #{rangeStats[type.eventType]}"
                    CUI.dom.append(statRow, label)
                    
                    CUI.dom.append(leftCol, statRow)
            
            # Right column
            rightCol = CUI.dom.div('tray-activitystatistic-col')
            for type, idx in typesArray
                if idx >= Math.ceil(typesArray.length / 2)
                    statRow = CUI.dom.div('tray-activitystatistic-stat-row')
                    icon = CUI.dom.span('tray-activitystatistic-icon')
                    icon.innerHTML = "<i class='fa #{type.icon}'></i>"
                    CUI.dom.append(statRow, icon)
                    
                    label = CUI.dom.span('tray-activitystatistic-stat-label')
                    label.textContent = "#{type.label}: #{rangeStats[type.eventType]}"
                    CUI.dom.append(statRow, label)
                    
                    CUI.dom.append(rightCol, statRow)
            
            # Add user stat to right column
            userStatRow = CUI.dom.div('tray-activitystatistic-stat-row')
            userIcon = CUI.dom.span('tray-activitystatistic-icon')
            userIcon.innerHTML = "<i class='fa fa-users'></i>"
            CUI.dom.append(userStatRow, userIcon)
            
            userLabel = CUI.dom.span('tray-activitystatistic-stat-label')
            userLabel.textContent = "#{$$('tray-activitystatistic.USER_COUNT')}: #{rangeStats.user.length}"
            if rangeStats.user.length > 0
                userLabel.title = rangeStats.user.join(', ')
            CUI.dom.append(userStatRow, userLabel)
            CUI.dom.append(rightCol, userStatRow)
            
            CUI.dom.append(twoColDiv, leftCol)
            CUI.dom.append(twoColDiv, rightCol)
            CUI.dom.append(rangeDiv, twoColDiv)
            CUI.dom.append(content, rangeDiv)
        
        return content

    updateTrayButton: =>
        that = @
        
        @getTotalCount().then((countData) ->
            if that.trayButton
                that.trayButton.setText("#{countData.total}/#{countData.users}")
        ).catch((error) ->
            console.error('Error updating tray button:', error)
        )

    getTrayButtons: =>
        that = @
        buttons = []
        
        button = new CUI.Button
            text: '0'
            class: 'tray-activitystatistic-button'
            icon_left: new CUI.Icon(class: 'fa-bar-chart')
            tooltip:
                text: $$('tray-activitystatistic-button.tooltip')            
            onClick: (evt, btn) =>
                that.getActivityStats().then((stats) ->
                    popup = new CUI.Popover
                        element: btn
                        trigger: 'click'
                        placement: "ws"
                        pane:
                            # titel of popovers
                            header_left: new CUI.Label(text: $$('tray-activitystatistic-button.popover.headline'))
                            content: that.createPopupContent(stats)
                    popup.show()
                ).catch((error) ->
                    console.error('Error loading activity stats:', error)
                    CUI.toaster({text: $$('tray-activitystatistic.fehler_beim_laden'), show_ms: 3000})
                )
        
        buttons.push(button)
        @trayButton = button
        
        # Initial update
        @updateTrayButton()
        
        return buttons

    updateDisplay: =>
        @updateTrayButton()

    getDisplay: =>
        super()
        
        # Initial render
        CUI.dom.append(@display, @getTrayButtons())
        
        # Update every 10 seconds
        @updateInterval = setInterval(=>
            @updateDisplay()
        , 10000)
        
        return @display

    destroy: =>
        if @updateInterval
            clearInterval(@updateInterval)
        super()


ez5.session_ready ->
    ez5.tray.registerApp(new TrayActivityStatisticApp())
