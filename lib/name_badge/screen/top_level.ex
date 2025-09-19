defmodule NameBadge.Screen.TopLevel do
  use NameBadge.Screen

  require Logger

  @screens [
    {"Name Badge", NameBadge.Screen.NameBadge},
    {"Gallery", NameBadge.Screen.Gallery},
    {"Schedule", NameBadge.Screen.Schedule},
    {"Settings", NameBadge.Screen.Settings}
  ]

  def render(assigns) do
    """
    #place(top + center, dy: 12pt,
      align(center,
        stack(dir: ttb, spacing: 8pt,
          #{screen_texts(assigns)}
        )
      )
    )
    """
  end

  defp screen_texts(assigns) do
    @screens
    |> Enum.map(fn {name, _} ->
      {pre, post} =
        if name == assigns.current_screen_name do
          {">", "<"}
        else
          {" ", " "}
        end

      ~s|    text(size: 24pt, font: "Silkscreen", "#{pre} #{name} #{post}")|
    end)
    |> Enum.join(",\n")
  end

  defp all_screens, do: @screens

  def init(_opts, screen) do
    {name, _module} = Enum.at(@screens, 0)

    screen =
      screen
      |> assign(:screen_index, 0)
      |> assign(:screens, @screens)
      |> assign(:current_screen_name, name)
      |> assign(:button_hints, %{a: "Next Page", b: "Select"})
      |> assign(:menu_open?, false)

    {:ok, screen}
  end

  def handle_button("BTN_1", 0, screen) do
    Logger.info("BTN_1: 0")
    new_index = rem(screen.assigns.screen_index + 1, length(@screens))
    {name, _module} = Enum.at(@screens, new_index)

    screen =
      screen
      |> assign(:screen_index, new_index)
      |> assign(:current_screen_name, name)

    Logger.info("Button 1 pressed, moving to #{name}")
    {:render, screen}
  end

  def handle_button("BTN_2", 0, screen) do
    Logger.info("BTN_2: 0")
    {_name, module} = Enum.at(@screens, screen.assigns.screen_index)

    {:render, navigate(screen, module)}
  end

  def handle_button(button_name, value, screen) do
    Logger.info("#{button_name}: #{value}")
    {:norender, screen}
  end
end
