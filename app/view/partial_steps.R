box::use(
  shiny[div, p, tags]
)
# This is where the content for the steps in the tutorial will go

placeholder_img <- 

step_one_img <- c("static/tut_1.png")
step_two_img <- c("static/tut_2.png")
step_three_img <- c("static/tut_3.png")
step_four_img <- c("static/tut_4.png")

step_one_text <- div(
  p("Welcome! This is the story of me, Joshua, a new data science intern at a fancy data science company."),
  p("I just started out so to get our bearings on fitting neural networks the manager gave us a simple dataset to start out on. The dataset we are currently working with is a two dimensional dataset like this")
)

step_two_text <- div(
  p("Before fitting the model I had to think about the number of layers and the number of neurons."),
  p("For the number of hidden layers since this is a small dataset let's do one layer and for the number of neurons since there are two variables in this dataset, let's do four neurons and see what the fit is."),
  p("Split the dataset into training and testing and with a bit of Pytorch magic I finally made the model. Let's take a look at the model fit on the entire space now."),
  p("Uh oh something doesn't seem right, the model returns back this: a sort of linear line.")
)

step_three_text <- div(
  p("Now is the developer wrong or the model wrong? Clearly something is wrong and the numbers show that the model didn't mess up, it learned its task and the metrics look fantastic, so the culprit should be the developer who said that they can fit the model."),
  p("And just like that your manager takes the dataset and manages to fit a model with the same number of neurons as you did but with a better fit")
)

step_four_text <- div(
  p("Disheartened you look back at the network you made, and decided to scrap everything and rewrite everything in a caffeine fueled craze, the final Hail Mary."),
  p("Surprisingly you stumble upon a good model with four neurons that you were planning on using. Ecstatic you go to your manager eager to prove yourself but deep inside,"),
  p("You know that you did knew the same steps as you did last time."),
  p("So what exactly happened, how can the same number of neurons in a single neural network create such drastic changes?"),
  p("Let's explore it!")
)

