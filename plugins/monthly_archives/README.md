# Plugin: MonthlyArchives

Plugin that counts entries by month. Outputs HTML or JSON depending on mode

- html: template instance variable @monthly_archives_content (String, the rendered monthly_archives.erb)
- json: monthly_archives.json (object of year, month and count)

Entries with index: false are excluded

## monthly_archives.erb

@archives is a hash of year => { month => count }. Years are in descending order, months in ascending order

Example

```erb
<div class="monthly-archives">
  <% @archives.each do |year, months| %>
  <details>
    <summary><%== year %></summary>
    <ul class="ms-3">
      <% months.each do |month, count| %>
      <% mm = month.to_s.rjust(2, "0") %>
      <li><a href="/archives/<%== year %>/<%== mm %>"><%== month %> (<%== count %>)</a></li>
      <% end %>
    </ul>
  </details>
  <% end %>
</div>
```
