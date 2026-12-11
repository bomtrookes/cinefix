# Tickets: one per trip to the cinema, shown as paper tickets. A ticket can
# be added on its own (seeing a film again, or before rating it), or comes
# from ticking "Seen at the cinema" on the rating form.
class TicketStubsController < ApplicationController
  before_action :authenticate_user!, except: :index
  before_action :set_ticket, only: [:edit, :update, :destroy]

  def index
    @user = User.find(params[:user_id])
    require_visible_profile(@user)
    all = @user.tickets.to_a
    @numbers = Ticket.numbering(all)
    @years = all.map { |t| t.seen_on.year }.uniq.sort.reverse
    @year = params[:year].to_i if @years.include?(params[:year].to_i)
    @tickets = all.sort_by(&:sort_key).reverse
    @tickets = @tickets.select { |t| t.seen_on.year == @year } if @year
    @total = all.size
    @films = FilmDetail.for(@tickets.map(&:api_id))
    @scores = @user.ratings.where(api_id: @tickets.map(&:api_id)).to_h { |r| [r.api_id, r] }
    @tickets.each { |t| t.rating = @scores[t.api_id] }

    # Just saved a ticket for a film they haven't rated: offer to rate it
    @rate_prompt = current_user.tickets.find_by(id: params[:rate]) if user_signed_in? && @user == current_user && params[:rate]
    @rate_prompt = nil if @rate_prompt&.rating
  end

  # Step 1 without a film: search for one. Step 2 with ?api_id: the details.
  def new
    @query = params[:q].to_s.strip
    if params[:api_id].present?
      @ticket = current_user.tickets.new(api_id: params[:api_id].to_i, seen_on: Date.current)
      load_film
    elsif @query.present?
      @results = SearchRank.sort(Array(Tmdb::Search.movie(@query)["results"]).first(12), @query) { |m| [m.title, m.original_title] }
    end
  end

  def create
    @ticket = current_user.tickets.new(ticket_params)
    if @ticket.save
      FilmDetail.for([@ticket.api_id]) # keep the title and poster handy for lists
      if @ticket.rating
        redirect_to user_ticket_stubs_path(current_user)
      else
        redirect_to user_ticket_stubs_path(current_user, rate: @ticket.id)
      end
    else
      load_film
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @film = FilmDetail.for([@ticket.api_id])[@ticket.api_id]
    @fresh = params[:new].present?
  end

  def update
    if @ticket.update(ticket_params.except(:api_id))
      redirect_to user_ticket_stubs_path(current_user)
    else
      @film = FilmDetail.for([@ticket.api_id])[@ticket.api_id]
      @fresh = params[:new].present?
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @ticket.destroy
    redirect_to user_ticket_stubs_path(current_user)
  end

  helper_method :ticket_number

  private

  # The ticket's position among the user's cinema trips, oldest = No. 1
  def ticket_number(ticket)
    return current_user.tickets.count + 1 if ticket.new_record?

    Ticket.numbering(current_user.tickets.to_a).dig(ticket.id, 0) || 1
  end

  def load_film
    @film = FilmDetail.for([@ticket.api_id])[@ticket.api_id]
    @my_rating = current_user.ratings.find_by(api_id: @ticket.api_id)
  end

  def set_ticket
    @ticket = current_user.tickets.find(params[:id])
  end

  def ticket_params
    params.require(:ticket).permit(:api_id, :seen_on, :cinema, :screen, :showtime)
  end
end
