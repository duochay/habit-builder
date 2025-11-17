<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <title>Habit Dashboard</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
<div class="container py-4">
  <h1>Habit Dashboard (Demo)</h1>
  <p>Demo user: @if($user) {{ $user->name }} ({{ $user->email }}) @endif</p>

  <h3>Habits</h3>
  <table class="table">
    <thead><tr><th>#</th><th>Tên</th><th>Mô tả</th><th>Streak</th><th>Điểm</th><th>Action</th></tr></thead>
    <tbody>
      @foreach($habits as $h)
      <tr>
        <td>{{ $h->id }}</td>
        <td>{{ $h->ten_thoi_quen }}</td>
        <td>{{ $h->mo_ta }}</td>
        <td>{{ $h->so_ngay_lien_tiep }} / {{ $h->longest_streak }}</td>
        <td>{{ $h->diem }}</td>
        <td>
          <form action="{{ url('/api/habits/'.$h->id.'/complete') }}" method="post" style="display:inline">
            @csrf
            <button class="btn btn-sm btn-success">Complete</button>
          </form>
        </td>
      </tr>
      @endforeach
    </tbody>
  </table>
</div>
</body>
</html>
